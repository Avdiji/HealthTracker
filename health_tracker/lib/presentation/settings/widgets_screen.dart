import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/theme.dart';
import '../../core/home_widgets/domain/home_widget_entity.dart';
import '../../services/android/home_widget_service.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../common/widgets/widgets.dart';

final canPinWidgetsProvider = FutureProvider.autoDispose<bool>((ref) => ref.watch(homeWidgetServiceProvider).canPin());

/// Me → Widgets: every home-screen widget with the user's own data, and a button to add it (F-HW-06).
class WidgetsScreen extends ConsumerWidget {
  const WidgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canPin = ref.watch(canPinWidgetsProvider).value;
    List<Widget> section(String title, Iterable<HomeWidgetKind> kinds) => [
      SectionLabel(title),
      for (final k in kinds) _WidgetCard(k, canAdd: canPin ?? false),
    ];
    return CalmScaffold(
      scroll: true,
      top: TopRow(left: BackLink(l10n.navMe)),
      children: [
        ScreenTitle(l10n.widgets),
        SubText(canPin == false ? l10n.widgetsNoPin : l10n.widgetsHint, top: 8),
        SubText(l10n.widgetsPrivacy, top: 8),
        ...section(l10n.widgetSets, HomeWidgetKind.values.where((k) => k.isSet)),
        ...section(l10n.widgetSingle, HomeWidgetKind.values.where((k) => !k.isSet)),
        const SizedBox(height: 30),
      ],
    );
  }
}

class _WidgetCard extends ConsumerStatefulWidget {
  const _WidgetCard(this.kind, {required this.canAdd});
  final HomeWidgetKind kind;
  final bool canAdd;

  @override
  ConsumerState<_WidgetCard> createState() => _WidgetCardState();
}

class _WidgetCardState extends ConsumerState<_WidgetCard> {
  Uint8List? _picture;

  /// Widgets follow the phone, not the theme chosen in the app, and so do their previews.
  bool? _dark;

  (int, int) get _cells => switch (widget.kind) {
    HomeWidgetKind.daySet || HomeWidgetKind.progressSet => (4, 5),
    HomeWidgetKind.stats => (4, 1),
    HomeWidgetKind.month => (3, 2),
    HomeWidgetKind.muscles => (3, 2),
    _ => (4, 2),
  };

  (String, String) get _text => switch (widget.kind) {
    HomeWidgetKind.food => (l10n.navFood, l10n.widgetFoodSub),
    HomeWidgetKind.workout => (l10n.workout, l10n.widgetWorkoutSub),
    HomeWidgetKind.stats => (l10n.widgetStatistics, l10n.widgetStatisticsSub),
    HomeWidgetKind.month => (l10n.month, l10n.widgetMonthSub),
    HomeWidgetKind.muscles => (l10n.widgetMuscles, l10n.widgetMusclesSub),
    HomeWidgetKind.daySet => (l10n.widgetDaySet, l10n.widgetDaySetSub),
    HomeWidgetKind.progressSet => (l10n.widgetProgressSet, l10n.widgetProgressSetSub),
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    if (dark == _dark) return;
    _dark = dark;
    final (w, h) = _cells;
    ref.read(homeWidgetServiceProvider).preview(widget.kind, w, h, dark: dark).then((p) {
      if (mounted) setState(() => _picture = p);
    });
  }

  Future<void> _add() async {
    try {
      await ref.read(homeWidgetServiceProvider).pin(widget.kind);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final (title, sub) = _text;
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_picture != null)
            Semantics(
              label: title,
              image: true,
              child: DecoratedBox(
                decoration: BoxDecoration(color: context.c.line, borderRadius: BorderRadius.circular(26)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Center(child: Image.memory(_picture!, scale: 3, gaplessPlayback: true)),
                ),
              ),
            ),
          ListRow(
            title: title,
            subtitle: sub,
            trailing: widget.canAdd ? RowAction(l10n.widgetAdd, onTap: _add) : null,
          ),
        ],
      ),
    );
  }
}
