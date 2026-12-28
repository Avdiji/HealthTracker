import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/assistant/state/assistant_provider.dart';
import '../../core/body/domain/body_entry_entity.dart';
import '../../core/body/state/body_provider.dart';
import '../../core/nutrition/domain/energy_calculator.dart';
import '../../core/nutrition/domain/nutrition_goal_entity.dart';
import '../../core/nutrition/state/nutrition_goal_provider.dart';
import '../../core/settings/domain/user_profile_entity.dart';
import '../../core/settings/state/profile_provider.dart';
import '../../core/settings/state/settings_provider.dart';
import '../../services/android/notification_service.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../../utils/extensions/num_ext.dart';
import '../assistant/ai_setup_form.dart';
import '../common/widgets/widgets.dart';
import 'profile_fields.dart';

/// Onboarding: about you → activity & goal → daily targets → AI (F-DS-04, F-NU-03, F-AI-02).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  bool _busy = false;
  UserProfile _p = UserProfile(
    birthDate: DateTime(DateTime.now().year - 30, 1, 1),
    sex: Sex.male,
    heightCm: 175,
    weightKg: 75,
    activity: ActivityLevel.moderate,
    goal: GoalType.maintain,
  );
  NutritionGoal? _goal;

  TargetSuggestion get _suggestion => EnergyCalculator.suggest(_p);

  void _next() {
    if (_step < 3) {
      setState(() {
        _step++;
        if (_step == 2) _goal = _suggestion.goal;
      });
    } else {
      _finish();
    }
  }

  Future<void> _finish() async {
    setState(() => _busy = true);
    try {
      // First the AI: when its key doesn't work, the user can fix it or go on without.
      if (!await ref.read(aiSetupProvider.notifier).connect()) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      if (ref.read(aiSetupProvider).provider != null) {
        await ref.read(notificationServiceProvider).requestPermission();
      }
      await ref.read(saveProfileProvider)(_p);
      await ref.read(saveGoalProvider)(_goal!);
      await ref.read(logBodyEntryProvider)(BodyEntry(day: Days.today, weight: _p.weightKg));
      await ref.read(updateSettingsProvider)((s) => s.copyWith(onboarded: true));
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final ai = ref.watch(aiSetupProvider).provider;
    return PopScope(
      canPop: _step == 0 && !_busy,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) setState(() => _step--);
      },
      child: CalmScaffold(
        top: StepBars(count: 4, done: _step + 1),
        bottom: PillButton(
          _step < 3
              ? 'Next'
              : ai == null
              ? 'Start tracking'
              : 'Test key & start',
          onPressed: _next,
          busy: _busy,
        ),
        children: switch (_step) {
          0 => [
            const ScreenTitle('About you', top: 40),
            const SubText('Used to estimate the calories you burn. It stays on this phone.'),
            const SizedBox(height: 26),
            AboutYouFields(profile: _p, onChanged: (p) => setState(() => _p = p)),
          ],
          1 => [
            const ScreenTitle('Activity & goal', top: 40),
            ActivityGoalFields(profile: _p, onChanged: (p) => setState(() => _p = p)),
          ],
          2 => _targets(c),
          _ => const [
            ScreenTitle('AI assistant', top: 40),
            SubText(
              'Optional. It logs meals from a photo, reads files and answers questions. Change it any time in Me.',
            ),
            SizedBox(height: 22),
            AiSetupForm(offerNone: true),
          ],
        },
      ),
    );
  }

  List<Widget> _targets(AppColors c) {
    final s = _suggestion;
    final g = _goal ?? s.goal;
    final u = ref.watch(unitsProvider);
    final adj = s.adjustment == 0
        ? ''
        : s.adjustment < 0
        ? ' − ${s.adjustment.abs().round()} for the cut'
        : ' + ${s.adjustment.round()} for the bulk';
    return [
      const ScreenTitle('Your daily targets', top: 40),
      const SubText('Suggested from your profile. Change anything you like.'),
      GestureDetector(
        onTap: () async {
          final v = await promptNumber(
            context,
            title: 'Daily ${u.e}',
            initial: u.energyOut(g.kcal),
            unit: u.e,
            decimal: false,
          );
          if (v != null) setState(() => _goal = NutritionGoal(kcal: u.energyIn(v), protein: g.protein, carbs: g.carbs));
        },
        child: HeroNumber(u.fmtEnergy(g.kcal), unit: u.e, top: 30),
      ),
      HeroLabel(['${s.bmr.grouped} BMR × ${_p.activity.factor}$adj']),
      const HairlineProgress(1, opacity: 0.25),
      StepperValue(
        top: 30,
        value: g.protein.round().toString(),
        unit: 'g protein · ${(g.protein / _p.weightKg).toStringAsFixed(1)} g / kg',
        onMinus: () =>
            setState(() => _goal = NutritionGoal(kcal: g.kcal, protein: (g.protein - 5).clamp(0, 500), carbs: g.carbs)),
        onPlus: () =>
            setState(() => _goal = NutritionGoal(kcal: g.kcal, protein: (g.protein + 5).clamp(0, 500), carbs: g.carbs)),
      ),
      const SizedBox(height: 20),
      FieldRow(
        label: 'Carbs · optional',
        value: g.carbs == null ? '–' : g.carbs!.round().toString(),
        unit: 'g',
        muted: g.carbs == null,
        onTap: () async {
          final v = await promptNumber(context, title: 'Carbs target', initial: g.carbs, unit: 'g', decimal: false);
          setState(() => _goal = NutritionGoal(kcal: g.kcal, protein: g.protein, carbs: v));
        },
      ),
    ];
  }
}
