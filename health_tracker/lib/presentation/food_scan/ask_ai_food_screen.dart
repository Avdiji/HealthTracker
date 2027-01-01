import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/assistant/domain/ai_task_entity.dart';
import '../../core/dictation/state/dictation_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';

/// What the screen starts with when it was opened from a widget.
enum AskAiFoodStart { text, dictation, camera }

/// A dish in words, as a photo, or both; or a photo of a nutrition label. The user's AI estimates it.
/// The result is a proposal to review (F-FS-03 / F-FS-04 / F-FS-06).
class AskAiFoodScreen extends ConsumerStatefulWidget {
  const AskAiFoodScreen({
    super.key,
    required this.meal,
    required this.day,
    this.initialText = '',
    this.start = AskAiFoodStart.text,
  });
  final Meal meal;
  final DateTime day;
  final String initialText;
  final AskAiFoodStart start;

  @override
  ConsumerState<AskAiFoodScreen> createState() => _AskAiFoodScreenState();
}

class _AskAiFoodScreenState extends ConsumerState<AskAiFoodScreen> {
  late final _text = TextEditingController(text: widget.initialText);
  bool _label = false;
  String? _photo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      switch (widget.start) {
        case AskAiFoodStart.text:
          break;
        case AskAiFoodStart.dictation:
          ref.read(dictationProvider(_text).notifier).start();
        case AskAiFoodStart.camera:
          _pick(ImageSource.camera);
      }
    });
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// A label is read from its photo; a dish needs words or a photo.
  bool get _ready => _photo != null || (!_label && _text.text.trim().isNotEmpty);

  Future<void> _pick(ImageSource source) async {
    try {
      final x = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
      if (x != null && mounted) setState(() => _photo = x.path);
    } catch (e) {
      if (mounted) context.toast(ExceptionMapper.message(e));
    }
  }

  void _send() {
    // This screen stays open below the next one during the transition.
    ref.read(dictationProvider(_text).notifier).cancel();
    final text = _text.text.trim();
    askAi(
      context,
      ref,
      _label
          ? AiTaskKind.nutritionLabel
          : _photo == null
          ? AiTaskKind.mealText
          : AiTaskKind.mealPhoto,
      filePath: _photo,
      fileName: _photo == null ? null : l10n.photo,
      label: text.isNotEmpty ? text : (_label ? l10n.nutritionLabel : l10n.whatIAte),
      replace: true,
      params: {
        'meal': widget.meal.name,
        'day': widget.day.dayKey,
        if (widget.day.isToday) 'time': DateTime.now().hhmm,
        if (text.isNotEmpty) 'description': text,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final forMeal = l10n.forMeal(widget.meal.name);
    return CalmScaffold(
      top: TopRow(left: const CloseLink(), center: Text(l10n.askAi), right: const SizedBox(width: 12)),
      bottom: PillButton(l10n.estimate, onPressed: _ready ? _send : null),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Seg<bool>(
            values: const [false, true],
            selected: _label,
            label: (l) => l ? l10n.nutritionLabel : l10n.dish,
            onChanged: (l) => setState(() => _label = l),
          ),
        ),
        ScreenTitle(_label ? l10n.photographLabel : l10n.whatDidYouEat, top: 30, size: 22),
        SubText(_label ? l10n.labelSub(forMeal) : l10n.dishSub(forMeal), top: 8),
        const SizedBox(height: 12),
        FieldInput(
          label: _label ? l10n.noteOptional : l10n.description,
          controller: _text,
          hint: _label ? l10n.labelNoteHint : l10n.dishHint,
          maxLines: 5,
          dictation: true,
          autofocus: !_label && widget.initialText.isEmpty && widget.start == AskAiFoodStart.text,
          onChanged: (_) => setState(() {}),
        ),
        SectionLabel(_label ? l10n.photo : l10n.photoOptional),
        Hairlines(
          top: 6,
          children: [
            if (_photo != null)
              ListRow(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(File(_photo!), width: 56, height: 56, fit: BoxFit.cover, cacheWidth: 168),
                ),
                title: l10n.photoAdded,
                onDelete: () => setState(() => _photo = null),
              )
            else ...[
              AddRow(l10n.takePhoto, onTap: () => _pick(ImageSource.camera)),
              AddRow(l10n.chooseGallery, onTap: () => _pick(ImageSource.gallery)),
            ],
          ],
        ),
        SubText(l10n.nothingLoggedUntil, top: 14),
      ],
    );
  }
}
