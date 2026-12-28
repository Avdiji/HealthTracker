import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/assistant/domain/ai_task_entity.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';

/// A dish in words, as a photo, or both; or a photo of a nutrition label. The user's AI estimates it.
/// The result is a proposal to review (F-FS-03 / F-FS-04 / F-FS-06).
class AskAiFoodScreen extends ConsumerStatefulWidget {
  const AskAiFoodScreen({super.key, required this.meal, required this.day, this.initialText = ''});
  final Meal meal;
  final DateTime day;
  final String initialText;

  @override
  ConsumerState<AskAiFoodScreen> createState() => _AskAiFoodScreenState();
}

class _AskAiFoodScreenState extends ConsumerState<AskAiFoodScreen> {
  late final _text = TextEditingController(text: widget.initialText);
  bool _label = false;
  String? _photo;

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
      fileName: _photo == null ? null : 'Photo',
      label: text.isNotEmpty ? text : (_label ? 'Nutrition label' : 'What I ate'),
      replace: true,
      params: {
        'meal': widget.meal.label.toLowerCase(),
        'day': widget.day.dayKey,
        if (widget.day.isToday) 'time': DateFmt.time(DateTime.now()),
        if (text.isNotEmpty) 'description': text,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal.label.toLowerCase();
    return CalmScaffold(
      top: const TopRow(left: CloseLink(), center: Text('Ask AI'), right: SizedBox(width: 12)),
      bottom: PillButton('Estimate', onPressed: _ready ? _send : null),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Seg<bool>(
            values: const [false, true],
            selected: _label,
            label: (l) => l ? 'Nutrition label' : 'Dish',
            onChanged: (l) => setState(() => _label = l),
          ),
        ),
        ScreenTitle(_label ? 'Photograph the label' : 'What did you eat?', top: 30, size: 22),
        SubText(
          _label
              ? 'The AI reads the label and proposes one serving for $meal.'
              : 'Describe it, add a photo, or both. The AI estimates each dish and proposes it for $meal.',
          top: 8,
        ),
        const SizedBox(height: 12),
        FieldInput(
          label: _label ? 'Note · optional' : 'Description',
          controller: _text,
          hint: _label ? 'I had half the pack' : '2 eggs, toast with butter, a latte',
          maxLines: 5,
          autofocus: !_label && widget.initialText.isEmpty,
          onChanged: (_) => setState(() {}),
        ),
        SectionLabel(_label ? 'Photo' : 'Photo · optional'),
        Hairlines(
          top: 6,
          children: [
            if (_photo != null)
              ListRow(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(File(_photo!), width: 56, height: 56, fit: BoxFit.cover, cacheWidth: 168),
                ),
                title: 'Photo added',
                onDelete: () => setState(() => _photo = null),
              )
            else ...[
              AddRow('Take photo', onTap: () => _pick(ImageSource.camera)),
              AddRow('Choose from gallery', onTap: () => _pick(ImageSource.gallery)),
            ],
          ],
        ),
        const SubText('Nothing is logged until you approve it.', top: 14),
      ],
    );
  }
}
