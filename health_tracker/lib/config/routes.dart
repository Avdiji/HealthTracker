import 'package:flutter/material.dart';

/// Navigation helpers. Screens with arguments expose a static `route(...)`; these are the named entry points.
final class Routes {
  const Routes._();

  static const home = '/';
  static const onboarding = '/onboarding';

  /// Global navigator, used to open screens from notifications.
  static final navigatorKey = GlobalKey<NavigatorState>();

  static Future<T?> push<T>(BuildContext context, Widget screen) =>
      Navigator.of(context).push<T>(MaterialPageRoute(builder: (_) => screen));

  static Future<T?> replace<T>(BuildContext context, Widget screen) =>
      Navigator.of(context).pushReplacement<T, Object?>(MaterialPageRoute(builder: (_) => screen));

  /// Opens a screen from outside the widget tree (e.g. a notification tap).
  static Future<void> open(Widget screen) async {
    await navigatorKey.currentState?.push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}
