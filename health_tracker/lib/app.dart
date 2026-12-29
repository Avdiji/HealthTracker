import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'config/routes.dart';
import 'config/theme.dart';
import 'core/settings/domain/app_settings_entity.dart';
import 'core/settings/state/settings_provider.dart';
import 'l10n/l10n.dart';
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
    final language = settings.value?.language;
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
