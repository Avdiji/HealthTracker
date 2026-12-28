import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/theme.dart';

/// Screen frame of the Calm Timeline design: 28 px side padding, a top row, content and one bottom action.
class CalmScaffold extends StatelessWidget {
  const CalmScaffold({
    super.key,
    this.top,
    required this.children,
    this.bottom,
    this.scroll = true,
    this.embedded = false,
    this.padding = const EdgeInsets.fromLTRB(28, 14, 28, 0),
    this.controller,
  });

  final Widget? top;
  final List<Widget> children;

  /// Usually a [PillButton]; sits at the bottom with 24 px margin.
  final Widget? bottom;

  /// Scrolls the children (default). Set false for screens that lay out a full column themselves.
  final bool scroll;

  /// Inside the home shell: no own [Scaffold].
  final bool embedded;
  final EdgeInsets padding;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final body = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ?top,
          Expanded(
            child: scroll
                ? ListView(controller: controller, padding: const EdgeInsets.only(bottom: 16), children: children)
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
          if (bottom != null) Padding(padding: const EdgeInsets.only(top: 10, bottom: 24), child: bottom),
        ],
      ),
    );
    if (embedded) return body;
    return Scaffold(body: SafeArea(child: body));
  }
}

/// Row at the top of a screen: date / back link on the left, text tabs or an action on the right.
class TopRow extends StatelessWidget {
  const TopRow({super.key, this.left, this.center, this.right});
  final Widget? left;
  final Widget? center;
  final Widget? right;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 30,
    child: Row(
      children: [
        ?left,
        const Spacer(),
        if (center != null) ...[center!, const Spacer()],
        ?right,
      ],
    ),
  );
}

/// Muted text in the top row: "Fri, 18 Dec", "Week 3 of 8".
class TopLabel extends StatelessWidget {
  const TopLabel(this.text, {super.key, this.onTap});
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.opaque,
    child: Text(text, style: AppText.small(context.c)),
  );
}

/// "← Me" – pops the route.
class BackLink extends StatelessWidget {
  const BackLink(this.label, {super.key, this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap ?? () => Navigator.of(context).maybePop(),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text('← $label', style: AppText.small(context.c)),
    ),
  );
}

/// "✕" – closes the route.
class CloseLink extends StatelessWidget {
  const CloseLink({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap ?? () => Navigator.of(context).maybePop(),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(0, 4, 12, 4),
      child: Text('✕', style: TextStyle(fontSize: 15, color: context.c.mute)),
    ),
  );
}

/// Accent text action: "Edit", "Finish", "Start →".
class TextLink extends StatelessWidget {
  const TextLink(this.label, {super.key, this.onTap, this.size = 14, this.color, this.weight = FontWeight.w500});
  final String label;
  final VoidCallback? onTap;
  final double size;
  final Color? color;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        label,
        style: TextStyle(fontSize: size, color: color ?? context.c.accent, fontWeight: weight),
      ),
    ),
  );
}

/// Screen title, 28 px regular.
class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.text, {super.key, this.top = 30, this.size = 28});
  final String text;
  final double top;
  final double size;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Text(text, style: AppText.title(context.c).copyWith(fontSize: size)),
  );
}

/// Muted sub line below a title.
class SubText extends StatelessWidget {
  const SubText(this.text, {super.key, this.top = 4, this.align});
  final String text;
  final double top;
  final TextAlign? align;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top),
    child: Text(text, style: AppText.small(context.c), textAlign: align),
  );
}

/// Uppercase section label: "TEMPLATES".
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.top = 26, this.trailing});
  final String text;
  final double top;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: 2),
    child: Row(
      children: [
        Expanded(child: Text(text.toUpperCase(), style: AppText.section(context.c))),
        ?trailing,
      ],
    ),
  );
}

/// Shows a value of an [AsyncValue] with quiet loading and error states.
class AsyncView<T> extends StatelessWidget {
  const AsyncView(this.value, {super.key, required this.builder, this.loading});
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final Widget? loading;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncData(:final value) => builder(value),
    AsyncError(:final error) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text('$error', style: AppText.small(context.c).copyWith(color: context.c.warn)),
    ),
    _ => loading ?? const SizedBox(height: 40),
  };
}

extension ToastContext on BuildContext {
  void toast(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 3)));
  }
}
