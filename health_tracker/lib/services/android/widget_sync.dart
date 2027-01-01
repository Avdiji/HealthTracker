import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../core/home_widgets/data/widget_snapshot.dart';
import '../../core/home_widgets/state/widget_actions.dart';
import '../../core/sessions/state/active_session_provider.dart';
import '../../core/settings/data/settings_repo_impl.dart';
import '../../core/training_check/state/training_check_provider.dart';
import '../../l10n/l10n.dart';
import '../db/app_database.dart';
import 'home_widget_service.dart';

/// Keeps the home-screen widgets up to date while the app is open, and the app up to date with what a widget saved.
///
/// Buttons of a widget run in a second isolate with a database connection of its own ([widgetCallback]), also while
/// the app is open. That one reports through [_portName], because neither side sees the writes of the other.
final class WidgetSync {
  WidgetSync(this._ref);
  final Ref _ref;

  static const _portName = 'app.healthtracker/widget-saved';
  static const _delay = Duration(milliseconds: 500);

  final _port = ReceivePort();
  StreamSubscription<void>? _changes;
  Timer? _timer;
  Future<void> _last = Future.value();

  void start() {
    final db = _ref.read(appDatabaseProvider);
    _changes = db.tableUpdates().listen((_) => publishSoon());
    IsolateNameServer.removePortNameMapping(_portName);
    IsolateNameServer.registerPortWithName(_port.sendPort, _portName);
    _port.listen((_) async {
      db.notifyUpdates({for (final t in db.allTables) TableUpdate.onTable(t)});
      await _ref.read(activeSessionProvider.notifier).sync();
    });
    HomeWidget.registerInteractivityCallback(widgetCallback).ignore();
    publishSoon();
  }

  void dispose() {
    _timer?.cancel();
    _changes?.cancel();
    IsolateNameServer.removePortNameMapping(_portName);
    _port.close();
  }

  /// Several changes in a row are published once.
  void publishSoon() {
    _timer?.cancel();
    _timer = Timer(_delay, () => _last = _last.then((_) => _publish(_ref.read)));
  }

  static void reportSaved() => IsolateNameServer.lookupPortByName(_portName)?.send(null);
}

final widgetSyncProvider = Provider((ref) {
  final s = WidgetSync(ref);
  ref.onDispose(s.dispose);
  return s;
});

typedef _Read = T Function<T>(ProviderListenable<T>);

/// Never throws: widgets are a bonus and keep showing what they have.
Future<void> _publish(_Read read) async {
  try {
    final service = read(homeWidgetServiceProvider);
    await service.publish(await read(widgetSnapshotProvider)(undo: await service.undo()));
  } catch (e) {
    debugPrint('Widgets not updated: $e');
  }
}

Future<void> _queue = Future.value();

/// Runs a button of a widget; called by Android in an isolate without UI, also when the app is closed. `refresh`
/// saves nothing and only brings the widgets up to date, e.g. on a new day.
@pragma('vm:entry-point')
Future<void> widgetCallback(Uri? uri) => _queue = _queue.then((_) => _run(uri));

Future<void> _run(Uri? uri) async {
  final db = AppDatabase();
  final c = ProviderContainer(overrides: [appDatabaseProvider.overrideWithValue(db)]);
  try {
    await initializeDateFormatting();
    final language = (await c.read(settingsRepoProvider).getSettings()).language;
    L10n.use(
      language != null
          ? L10n.localeOf(language)
          : basicLocaleListResolution(PlatformDispatcher.instance.locales, L10n.supportedLocales),
    );
    final service = c.read(homeWidgetServiceProvider);
    if (uri != null && uri.host == 'save') {
      try {
        await service.saveUndo(await c.read(widgetActionsProvider)(uri, undo: await service.undo()));
      } catch (e) {
        debugPrint('Widget action failed: $e');
      }
      WidgetSync.reportSaved();
    }
    await _publish(c.read);
    await c.read(trainingCheckRunnerProvider).done;
  } catch (e) {
    debugPrint('Widget call failed: $e');
  } finally {
    c.dispose();
    await db.close();
  }
}
