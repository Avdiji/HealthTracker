import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/constants.dart';
import 'config/routes.dart';
import 'config/theme.dart';
import 'core/assistant/state/assistant_connection_provider.dart';
import 'core/settings/domain/app_settings_entity.dart';
import 'core/settings/state/settings_provider.dart';
import 'presentation/approvals/proposal_review_screen.dart';
import 'presentation/onboarding/onboarding_screen.dart';
import 'presentation/shell/home_shell.dart';
import 'services/android/notification_service.dart';

class HealthTrackerApp extends ConsumerStatefulWidget {
  const HealthTrackerApp({super.key});

  @override
  ConsumerState<HealthTrackerApp> createState() => _HealthTrackerAppState();
}

class _HealthTrackerAppState extends ConsumerState<HealthTrackerApp> {
  @override
  void initState() {
    super.initState();
    NotificationService.onOpenProposal = (id) => Routes.open(ProposalReviewScreen(id: id));
    ref.read(notificationServiceProvider).init();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    // Keeps the Claude connection alive for the whole app lifetime (does nothing until paired).
    ref.watch(assistantConnectionProvider);
    final theme = settings.value?.theme ?? ThemePref.system;
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      navigatorKey: Routes.navigatorKey,
      // en_GB: date pickers use dd/mm/yyyy and weeks start on Monday.
      locale: const Locale('en', 'GB'),
      supportedLocales: const [Locale('en', 'GB')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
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
          child: child!,
        );
      },
      home: switch (settings) {
        AsyncData(:final value) => value.onboarded ? const HomeShell() : const OnboardingScreen(),
        _ => const Scaffold(),
      },
    );
  }
}
