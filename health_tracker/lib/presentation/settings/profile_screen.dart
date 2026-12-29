import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/domain/user_profile_entity.dart';
import '../../core/settings/state/profile_provider.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../common/widgets/widgets.dart';
import '../onboarding/profile_fields.dart';

/// Profile editor: same fields as onboarding.
class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  UserProfile? _p;

  @override
  Widget build(BuildContext context) {
    final p = _p ?? ref.watch(profileProvider).value;
    if (p == null) return const Scaffold(body: SizedBox.shrink());
    return CalmScaffold(
      scroll: true,
      top: TopRow(left: BackLink(l10n.navMe)),
      bottom: PillButton(
        l10n.save,
        onPressed: _p == null
            ? null
            : () async {
                try {
                  await ref.read(saveProfileProvider)(_p!);
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) context.toast(ExceptionMapper.message(e));
                }
              },
      ),
      children: [
        ScreenTitle(l10n.profile),
        SubText(l10n.profileWeightSub),
        const SizedBox(height: 18),
        AboutYouFields(profile: p, onChanged: (x) => setState(() => _p = x)),
        ActivityGoalFields(profile: p, onChanged: (x) => setState(() => _p = x)),
      ],
    );
  }
}
