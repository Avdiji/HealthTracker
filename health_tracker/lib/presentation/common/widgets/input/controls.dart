import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../config/theme.dart';
import '../../../../core/dictation/state/dictation_provider.dart';
import '../../../../l10n/l10n.dart';
import '../../../../utils/exceptions/exception_mapper.dart';

/// The one accent pill button of a screen.
class PillButton extends StatelessWidget {
  const PillButton(this.label, {super.key, required this.onPressed, this.height = 52, this.busy = false, this.color});
  final String label;
  final VoidCallback? onPressed;
  final double height;
  final bool busy;

  /// Fill colour; the accent by default (e.g. `c.warn` for a destructive action).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final enabled = onPressed != null && !busy;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Material(
        color: color ?? c.accent,
        borderRadius: BorderRadius.circular(height / 2),
        child: InkWell(
          borderRadius: BorderRadius.circular(height / 2),
          onTap: enabled ? onPressed : null,
          child: SizedBox(
            height: height,
            child: Center(
              child: busy
                  ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 1.5, color: c.bg))
                  : Text(
                      label,
                      style: TextStyle(color: c.bg, fontSize: 15, fontWeight: FontWeight.w500),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Secondary button with a hairline border (`.btn2`).
class OutlinePill extends StatelessWidget {
  const OutlinePill(this.label, {super.key, required this.onPressed, this.color, this.height = 48});
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Material(
      color: Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: c.line)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: SizedBox(
          height: height,
          child: Center(
            child: Text(
              label,
              style: TextStyle(color: color ?? c.text, fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ),
      ),
    );
  }
}

/// Round − / + button of the steppers.
class StepButton extends StatelessWidget {
  const StepButton(this.symbol, {super.key, required this.onTap, this.onLongPress, this.size = 40, this.color});
  final String symbol;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap == null
          ? null
          : () {
              HapticFeedback.selectionClick();
              onTap!();
            },
      onLongPress: onLongPress,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.line),
        ),
        alignment: Alignment.center,
        child: Text(
          symbol,
          style: TextStyle(fontSize: size / 2, fontWeight: FontWeight.w300, color: color ?? c.text, height: 1),
        ),
      ),
    );
  }
}

/// Big value with − and + on either side (logger, portion, targets).
class StepperValue extends StatelessWidget {
  const StepperValue({
    super.key,
    required this.value,
    required this.unit,
    required this.onMinus,
    required this.onPlus,
    this.onTapValue,
    this.top = 12,
  });

  final String value;
  final String unit;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  /// Opens a keyboard input for the exact value.
  final VoidCallback? onTapValue;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          StepButton('−', onTap: onMinus),
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTapValue,
              child: Column(
                children: [
                  Text(value, style: AppText.big(c), textAlign: TextAlign.center),
                  const SizedBox(height: 4),
                  Text(unit, style: AppText.small(c), textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
          StepButton('+', onTap: onPlus),
        ],
      ),
    );
  }
}

/// Small switch (`.sw`).
class CalmSwitch extends StatelessWidget {
  const CalmSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 34,
        height: 20,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(color: value ? c.accent : c.line, borderRadius: BorderRadius.circular(10)),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: c.bg,
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 2, offset: Offset(0, 1))],
          ),
        ),
      ),
    );
  }
}

/// Round check mark (`.ck`), for partial approval.
class CheckDot extends StatelessWidget {
  const CheckDot({super.key, required this.on, this.onTap});
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? c.accent : Colors.transparent,
          border: Border.all(color: on ? c.accent : c.mute, width: 1.5),
        ),
        alignment: Alignment.center,
        child: on ? Text('✓', style: TextStyle(fontSize: 11, color: c.bg, height: 1)) : null,
      ),
    );
  }
}

/// Radio dot (`.rd`).
class RadioDot extends StatelessWidget {
  const RadioDot({super.key, required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // Accent ring, a gap in the background colour, accent centre.
    return Container(
      width: 18,
      height: 18,
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: on ? c.accent : c.mute, width: 1.5),
      ),
      child: on
          ? DecoratedBox(
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.accent),
            )
          : null,
    );
  }
}

/// Read-only field (`.field`): small label, value, unit on the right. Tap to edit.
class FieldRow extends StatelessWidget {
  const FieldRow({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.onTap,
    this.muted = false,
    this.border = true,
    this.top = 0,
  });

  final String label;
  final String value;
  final String? unit;
  final VoidCallback? onTap;
  final bool muted;
  final bool border;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(top: top),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: border ? Border(bottom: BorderSide(color: c.line)) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: TextStyle(fontSize: 11, color: c.mute)),
            const SizedBox(height: 3),
            Row(
              children: [
                Expanded(
                  child: Text(value, style: TextStyle(fontSize: 17, color: muted ? c.mute : c.text)),
                ),
                if (unit != null) Text(unit!, style: TextStyle(fontSize: 14, color: c.mute)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Editable field in the same look as [FieldRow].
class FieldInput extends ConsumerWidget {
  const FieldInput({
    super.key,
    required this.label,
    required this.controller,
    this.unit,
    this.number = false,
    this.decimal = true,
    this.hint,
    this.onChanged,
    this.autofocus = false,
    this.maxLines = 1,
    this.textInputAction,
    this.onSubmitted,
    this.secret = false,
    this.dictation = false,
  });

  final String label;
  final TextEditingController controller;
  final String? unit;
  final bool number;
  final bool decimal;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final int maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  /// Hides the text and keeps it out of the keyboard's suggestions (API keys).
  final bool secret;

  /// Adds a microphone (F-AI-15). Only for texts that go to the AI. Dictated words call [onChanged] too.
  final bool dictation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final speech = dictation ? ref.watch(dictationProvider(controller)) : const DictationState();
    if (dictation) {
      ref.listen(dictationProvider(controller).select((s) => s.text), (_, text) {
        if (text != null) onChanged?.call(text);
      });
    }
    final field = Container(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            speech.listening ? l10n.listening : label,
            style: TextStyle(fontSize: 11, color: speech.listening ? c.accent : c.mute),
          ),
          Row(
            crossAxisAlignment: dictation ? CrossAxisAlignment.end : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: autofocus,
                  maxLines: maxLines,
                  minLines: 1,
                  obscureText: secret,
                  autocorrect: !secret,
                  enableSuggestions: !secret,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  textInputAction: textInputAction,
                  keyboardType: number ? TextInputType.numberWithOptions(decimal: decimal) : TextInputType.text,
                  inputFormatters: number ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))] : null,
                  style: TextStyle(fontSize: 17, color: c.text),
                  decoration: InputDecoration(
                    hintText: hint,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                ),
              ),
              if (unit != null) Text(unit!, style: TextStyle(fontSize: 14, color: c.mute)),
              if (dictation)
                DictationButton(
                  listening: speech.listening,
                  onTap: ref.read(dictationProvider(controller).notifier).toggle,
                ),
            ],
          ),
        ],
      ),
    );
    if (speech.error == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        Padding(
          padding: const EdgeInsets.only(top: 8),
          // Not a toast: that would be hidden behind a sheet.
          child: Text(ExceptionMapper.message(speech.error!), style: AppText.tiny(c).copyWith(color: c.warn)),
        ),
      ],
    );
  }
}

/// Microphone at the end of a [FieldInput]; filled while it listens.
class DictationButton extends StatelessWidget {
  const DictationButton({super.key, required this.listening, required this.onTap});
  final bool listening;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Tooltip(
      message: listening ? l10n.stopDictation : l10n.dictate,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(
            listening ? CupertinoIcons.mic_fill : CupertinoIcons.mic,
            size: 21,
            color: listening ? c.accent : c.mute,
          ),
        ),
      ),
    );
  }
}

/// "⌕ Search exercises" line input.
class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
    this.autofocus = false,
    this.top = 24,
  });
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final double top;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      margin: EdgeInsets.only(top: top),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Row(
        children: [
          Text('⌕', style: TextStyle(fontSize: 15, color: c.mute)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              autofocus: autofocus,
              onChanged: onChanged,
              style: TextStyle(fontSize: 15, color: c.text),
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                controller.clear();
                onChanged?.call('');
              },
              child: Text('✕', style: TextStyle(fontSize: 13, color: c.mute)),
            ),
        ],
      ),
    );
  }
}

/// Labelled choice rows with radio dots.
class RadioList<T> extends StatelessWidget {
  const RadioList({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    required this.label,
    this.hint,
  });

  final List<T> values;
  final T? selected;
  final ValueChanged<T> onChanged;
  final String Function(T) label;
  final String? Function(T)? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: Column(
        children: [
          for (final v in values)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(v),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.line)),
                ),
                child: Row(
                  children: [
                    RadioDot(on: v == selected),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label(v), style: TextStyle(fontSize: 15, color: c.text)),
                          if (hint?.call(v) != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Text(hint!(v)!, style: AppText.tiny(c)),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
