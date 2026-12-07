import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the process alive with an ongoing notification while "Always" mode is on (F-AI-05).
/// The relay connection itself runs in the app's main isolate.
final class ForegroundService {
  bool _initialized = false;

  void _init() {
    if (_initialized) return;
    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'claude_connection',
        channelName: 'Claude connection',
        channelDescription: 'Shown while HealthTracker stays reachable for Claude',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(showNotification: false),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        allowWakeLock: true,
      ),
    );
    _initialized = true;
  }

  Future<bool> get isRunning => FlutterForegroundTask.isRunningService;

  Future<void> start({required String text}) async {
    _init();
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.updateService(notificationTitle: 'HealthTracker', notificationText: text);
      return;
    }
    await FlutterForegroundTask.startService(
      serviceId: 4711,
      serviceTypes: [ForegroundServiceTypes.dataSync],
      notificationTitle: 'HealthTracker',
      notificationText: text,
      notificationButtons: [const NotificationButton(id: 'disconnect', text: 'Disconnect')],
      callback: startCallback,
    );
  }

  Future<void> update(String text) async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.updateService(notificationTitle: 'HealthTracker', notificationText: text);
    }
  }

  Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) await FlutterForegroundTask.stopService();
  }

  Future<bool> isIgnoringBatteryOptimizations() => FlutterForegroundTask.isIgnoringBatteryOptimizations;
  Future<bool> openBatterySettings() => FlutterForegroundTask.openIgnoreBatteryOptimizationSettings();

  /// "Disconnect" from the notification: forwarded to the main isolate.
  static void listen(void Function(Object data) onData) {
    FlutterForegroundTask.initCommunicationPort();
    FlutterForegroundTask.addTaskDataCallback(onData);
  }
}

@pragma('vm:entry-point')
void startCallback() => FlutterForegroundTask.setTaskHandler(_KeepAliveHandler());

/// Does no work itself; it only relays the notification button to the app.
class _KeepAliveHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationButtonPressed(String id) => FlutterForegroundTask.sendDataToMain(id);

  @override
  void onNotificationPressed() => FlutterForegroundTask.launchApp();
}

final foregroundServiceProvider = Provider<ForegroundService>((ref) => ForegroundService());
