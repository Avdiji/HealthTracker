import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import '../../core/home_widgets/domain/home_widget_entity.dart';

/// The home-screen widgets on the Android side (`android/…/widgets/`): hands them their data, adds new ones and draws
/// previews. Storage and background calls come from the `home_widget` package.
final class HomeWidgetService {
  static const _channel = MethodChannel('app.healthtracker/widgets');
  static const _snapshot = 'snapshot', _undo = 'undo';

  /// Stores [snapshot] and redraws every placed widget.
  Future<void> publish(Map<String, Object?> snapshot) async {
    await HomeWidget.saveWidgetData<String>(_snapshot, jsonEncode(snapshot));
    await _redraw();
  }

  /// Redraws with the data that is there, e.g. after an action failed.
  Future<void> _redraw() => HomeWidget.updateWidget(qualifiedAndroidName: '$_package.WidgetRefreshReceiver');
  static const _package = 'app.healthtracker.health_tracker.widgets';

  Future<WidgetUndo?> undo() async {
    final raw = await HomeWidget.getWidgetData<String>(_undo);
    if (raw == null) return null;
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (entryId: j['entry'] as int, savedId: j['saved'] as int, meal: j['meal'] as int);
  }

  Future<void> saveUndo(WidgetUndo? u) => HomeWidget.saveWidgetData<String>(
    _undo,
    u == null ? null : jsonEncode({'entry': u.entryId, 'saved': u.savedId, 'meal': u.meal}),
  );

  /// Whether the launcher lets apps add widgets.
  Future<bool> canPin() async {
    try {
      return await _channel.invokeMethod<bool>('canPin') ?? false;
    } on Exception catch (_) {
      return false;
    }
  }

  /// Asks the launcher to add a widget; Android shows its own question first. [stat] is what a statistics widget shows.
  Future<void> pin(HomeWidgetKind kind, {String? stat}) =>
      _channel.invokeMethod('pin', {'kind': kind.name, 'config': ?stat});

  /// A picture of the widget with the user's own data, [columns] × [rows] cells. Null where Android can't draw (tests).
  Future<Uint8List?> preview(HomeWidgetKind kind, int columns, int rows, {required bool dark}) async {
    try {
      return await _channel.invokeMethod<Uint8List>('preview', {
        'kind': kind.name,
        'columns': columns,
        'rows': rows,
        'dark': dark,
      });
    } on Exception catch (_) {
      return null;
    }
  }
}

final homeWidgetServiceProvider = Provider((ref) => HomeWidgetService());
