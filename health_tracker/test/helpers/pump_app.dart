import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health_tracker/config/theme.dart';
import 'package:health_tracker/core/settings/domain/app_settings_entity.dart';
import 'package:health_tracker/core/settings/state/settings_provider.dart';

/// Shows [child] in the light theme on a phone-sized screen, with default settings. No database is opened:
/// override every provider the widget reads.
Future<void> pumpApp(WidgetTester t, Widget child, {List<Override> overrides = const []}) async {
  t.view
    ..physicalSize = const Size(412, 870)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        settingsProvider.overrideWith((ref) => Stream.value(const AppSettings(onboarded: true))),
        ...overrides,
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: child),
      ),
    ),
  );
  await t.pumpAndSettle();
}
