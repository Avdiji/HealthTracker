import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../config/theme.dart';
import '../../core/assistant/domain/handoff_entity.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../utils/extensions/date_ext.dart';
import '../common/widgets/assistant_widgets.dart';
import '../common/widgets/widgets.dart';

/// Meal photo or nutrition label → Claude app. The result comes back as a proposal (F-FS-02 / F-FS-03).
class PhotoCaptureScreen extends ConsumerStatefulWidget {
  const PhotoCaptureScreen({super.key, required this.meal, required this.day});
  final Meal meal;
  final DateTime day;

  @override
  ConsumerState<PhotoCaptureScreen> createState() => _PhotoCaptureScreenState();
}

class _PhotoCaptureScreenState extends ConsumerState<PhotoCaptureScreen> {
  HandoffKind _kind = HandoffKind.mealPhoto;

  Future<void> _pick(ImageSource source) async {
    final x = await ImagePicker().pickImage(source: source, maxWidth: 1600, imageQuality: 85);
    if (x == null || !mounted) return;
    final now = DateTime.now();
    await askClaude(
      context,
      ref,
      _kind,
      filePath: x.path,
      mimeType: 'image/jpeg',
      params: {
        'meal': widget.meal.label.toLowerCase(),
        'day': widget.day.dayKey,
        if (widget.day.isToday) 'time': DateFmt.time(now),
      },
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CalmScaffold(
      top: const TopRow(left: CloseLink(), center: Text('Photo → Claude'), right: SizedBox(width: 12)),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PillButton('Take photo', onPressed: () => _pick(ImageSource.camera)),
          const SizedBox(height: 10),
          OutlinePill('Choose from gallery', onPressed: () => _pick(ImageSource.gallery)),
        ],
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Seg<HandoffKind>(
            values: const [HandoffKind.mealPhoto, HandoffKind.nutritionLabel],
            selected: _kind,
            label: (k) => k == HandoffKind.mealPhoto ? 'Meal' : 'Nutrition label',
            onChanged: (k) => setState(() => _kind = k),
          ),
        ),
        const ScreenTitle('Claude estimates, you approve', top: 36, size: 22),
        SubText(
          _kind == HandoffKind.mealPhoto
              ? 'The photo goes to the Claude app with a short instruction. Claude estimates each dish with its '
                    'portion and sends a proposal for ${widget.meal.label.toLowerCase()}: one entry per dish, '
                    'ingredients only as a note. Nothing is logged until you approve it.'
              : 'Claude reads the label and proposes one serving as an entry for '
                    '${widget.meal.label.toLowerCase()}. You check the amount before it is logged.',
          top: 10,
        ),
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Text('Tip: barcodes are quicker – they work without Claude.', style: AppText.tiny(c)),
        ),
      ],
    );
  }
}
