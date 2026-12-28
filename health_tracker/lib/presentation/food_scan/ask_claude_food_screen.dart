import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/assistant/domain/handoff_entity.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';

/// A dish in words, as a photo, or both → Claude app; or a photo of a nutrition label.
/// The result comes back as a proposal (F-FS-03 / F-FS-04 / F-FS-06).
class AskClaudeFoodScreen extends ConsumerStatefulWidget {
  const AskClaudeFoodScreen({super.key, required this.meal, required this.day, this.initialText = ''});
  final Meal meal;
  final DateTime day;
  final String initialText;

  @override
  ConsumerState<AskClaudeFoodScreen> createState() => _AskClaudeFoodScreenState();
}

class _AskClaudeFoodScreenState extends ConsumerState<AskClaudeFoodScreen> {
  late final _text = TextEditingController(text: widget.initialText);
  bool _label = false;
  String? _photo;
  bool _busy = false;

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

  Future<void> _send() async {
    setState(() => _busy = true);
    final text = _text.text.trim();
    final sent = await askClaude(
      context,
      ref,
      _label
          ? HandoffKind.nutritionLabel
          : _photo == null
          ? HandoffKind.mealText
          : HandoffKind.mealPhoto,
      filePath: _photo,
      mimeType: _photo == null ? null : 'image/jpeg',
      params: {
        'meal': widget.meal.label.toLowerCase(),
        'day': widget.day.dayKey,
        if (widget.day.isToday) 'time': DateFmt.time(DateTime.now()),
        if (text.isNotEmpty) 'description': text,
      },
    );
    if (!mounted) return;
    // Stay when Claude didn't open, so the description isn't lost.
    if (sent) {
      Navigator.pop(context);
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final meal = widget.meal.label.toLowerCase();
    return CalmScaffold(
      top: const TopRow(left: CloseLink(), center: Text('Ask Claude'), right: SizedBox(width: 12)),
      bottom: PillButton('Send to Claude', onPressed: _ready ? _send : null, busy: _busy),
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
              ? 'Claude reads the label and proposes one serving for $meal.'
              : 'Describe it, add a photo, or both. Claude estimates each dish and proposes it for $meal.',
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
                trailing: RowAction('Remove', danger: true, onTap: () => setState(() => _photo = null)),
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
