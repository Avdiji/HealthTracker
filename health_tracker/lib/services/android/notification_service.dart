import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../core/schedule/domain/schedule_usecases.dart';
import '../../l10n/l10n.dart';

/// Local notifications: "Ready for review: Lunch – 640 kcal" (F-AI-13) and "Missed yesterday: Push" (F-WO-12).
final class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// Set by the app: opens the review screen for a proposal id.
  static void Function(int proposalId)? onOpenProposal;

  /// Set by the app: shows today, where missed workouts can be skipped or moved.
  static void Function()? onOpenMissed;

  static const _missedPayload = 'missed';

  /// Android takes over a new name when the language changed.
  static AndroidNotificationDetails get _channel => AndroidNotificationDetails(
    'proposals',
    l10n.notifChannel,
    channelDescription: l10n.notifChannelSub,
    importance: Importance.high,
    priority: Priority.high,
  );

  static AndroidNotificationDetails get _missedChannel => AndroidNotificationDetails(
    'missed_workouts',
    l10n.notifMissedChannel,
    channelDescription: l10n.notifMissedChannelSub,
  );

  Future<void> init() async {
    if (_ready) return;
    await _plugin.initialize(
      // Android only uses the shape, so the launcher icon with its background would be a plain blob.
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_launcher_monochrome'),
      ),
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      Future<void>.delayed(const Duration(milliseconds: 600), () => _open(launch!.notificationResponse?.payload));
    }
    _ready = true;
  }

  void _open(String? payload) {
    if (payload == _missedPayload) return onOpenMissed?.call();
    final id = int.tryParse(payload?.replaceFirst('proposal:', '') ?? '');
    if (id != null) onOpenProposal?.call(id);
  }

  Future<bool> requestPermission() async =>
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission() ??
      false;

  Future<void> showProposal({required int id, required String title, required String summary}) async {
    await init();
    await _plugin.show(
      id: 1000 + id,
      title: l10n.notifTitle(title),
      body: l10n.notifBody(summary),
      notificationDetails: NotificationDetails(android: _channel),
      payload: 'proposal:$id',
    );
  }

  /// Negative ids, so they never meet the ones of proposals.
  static const _maxMissed = 20;
  Future<void> _missedQueue = Future.value();

  /// Replaces all reminders of missed workouts. Android shows them on its own, also when the app is closed.
  Future<void> scheduleMissed(List<MissedReminder> reminders) =>
      // One after the other: two runs at once would mix old and new ones.
      _missedQueue = _missedQueue.then((_) => _scheduleMissed(reminders)).catchError((Object _) {
        // Reminders are a bonus, the app shows missed workouts itself.
      });

  Future<void> _scheduleMissed(List<MissedReminder> reminders) async {
    await init();
    for (var i = 1; i <= _maxMissed; i++) {
      await _plugin.cancel(id: -i);
    }
    for (final (i, r) in reminders.take(_maxMissed).indexed) {
      await _plugin.zonedSchedule(
        id: -i - 1,
        title: l10n.notifMissedTitle(r.names.join(', ')),
        body: l10n.notifMissedBody,
        // A fixed moment, so the name of the phone's time zone is not needed.
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        notificationDetails: NotificationDetails(android: _missedChannel),
        // Around nine is good enough; exact alarms need a permission of their own.
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: _missedPayload,
      );
    }
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());
