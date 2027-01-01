import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'config/routes.dart';
import 'config/theme.dart';
import 'core/schedule/state/schedule_provider.dart';
import 'core/settings/domain/app_settings_entity.dart';
import 'core/settings/state/settings_provider.dart';
import 'l10n/l10n.dart';
import 'presentation/approvals/proposal_review_screen.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/shell/home_shell.dart';
import 'presentation/shell/widget_launch.dart';
import 'services/android/notification_service.dart';
import 'services/android/widget_sync.dart';

class HealthTrackerApp extends ConsumerStatefulWidget {
  const HealthTrackerApp({super.key});

  @override
  ConsumerState<HealthTrackerApp> createState() => _HealthTrackerAppState();
}

class _HealthTrackerAppState extends ConsumerState<HealthTrackerApp> {
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<Uri> _widgetTaps;

  @override
  void initState() {
    super.initState();
    NotificationService.onOpenProposal = (id) => Routes.open(ProposalReviewScreen(id: id));
    NotificationService.onOpenMissed = () {
      Routes.navigatorKey.currentState?.popUntil((r) => r.isFirst);
      ref.read(homeTabProvider.notifier).go(0);
    };
    ref.read(notificationServiceProvider).init();
    ref.read(widgetSyncProvider).start();
    _widgetTaps = HomeWidget.launches<Uri>((uri) => uri).listen((uri) => openFromWidget(ref, uri), onError: (_) {});
    _lifecycle = AppLifecycleListener(onResume: _refresh);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _widgetTaps.cancel();
    super.dispose();
  }

  /// Reminders and widgets depend on the day and the language, not only on the data.
  void _refresh() {
    _scheduleReminders();
    // After the next frame, which takes over a new language.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(widgetSyncProvider).publishSoon();
    });
  }

  /// After every change of the plans or the log, and after a language change, which the texts only follow with the
  /// next frame.
  void _scheduleReminders() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    final schedule = ref.read(scheduleProvider).value;
    if (schedule == null) return;
    ref.read(notificationServiceProvider).scheduleMissed(ref.read(missedRemindersProvider)(schedule)).ignore();
  });

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final language = settings.value?.language;
    ref.listen(scheduleProvider, (_, _) => _scheduleReminders());
    ref.listen(settingsProvider.select((s) => s.value?.language), (_, _) => _refresh());
    final theme = settings.value?.theme ?? ThemePref.system;
    return MaterialApp(
      onGenerateTitle: (_) => l10n.appName,
      debugShowCheckedModeBanner: false,
      navigatorKey: Routes.navigatorKey,
      // Null follows the phone.
      locale: language == null ? null : L10n.localeOf(language),
      supportedLocales: L10n.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: switch (theme) {
        ThemePref.light => ThemeMode.light,
        ThemePref.dark => ThemeMode.dark,
        ThemePref.system => ThemeMode.system,
      },
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: context.c.bg,
          ),
          child: L10nScope(child: child!),
        );
      },
      home: switch (settings) {
        AsyncData(:final value) => value.onboarded ? const HomeShell() : const OnboardingScreen(),
        _ => const Scaffold(),
      },
    );
  }
}
