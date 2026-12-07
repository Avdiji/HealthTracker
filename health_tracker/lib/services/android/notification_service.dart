import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Local notifications, e.g. "Claude proposed: Lunch – 640 kcal" (F-AI-13).
final class NotificationService {
  NotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();
  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  /// Set by the app: opens the review screen for a proposal id.
  static void Function(int proposalId)? onOpenProposal;

  static const _channel = AndroidNotificationDetails(
    'proposals',
    'Claude proposals',
    channelDescription: 'New entries from Claude that wait for your approval',
    importance: Importance.high,
    priority: Priority.high,
  );

  Future<void> init() async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher')),
      onDidReceiveNotificationResponse: (r) => _open(r.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      Future<void>.delayed(const Duration(milliseconds: 600), () => _open(launch!.notificationResponse?.payload));
    }
    _ready = true;
  }

  void _open(String? payload) {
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
      title: 'Claude proposed: $title',
      body: '$summary · tap to review',
      notificationDetails: const NotificationDetails(android: _channel),
      payload: 'proposal:$id',
    );
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) => NotificationService());
