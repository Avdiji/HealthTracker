import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../config/routes.dart';
import '../../config/theme.dart';
import '../../core/food_scan/domain/scan_result_entity.dart';
import '../../core/food_scan/state/food_scan_provider.dart';
import '../../core/nutrition/domain/food_log_entry_entity.dart';
import '../../utils/exceptions/exception_mapper.dart';
import '../common/widgets/widgets.dart';
import '../dishes/food_editor_screen.dart';
import '../nutrition/portion_screen.dart';

/// Barcode → my foods → Open Food Facts. Works without Claude (F-FS-01). Pops `true` after logging.
class BarcodeScanScreen extends ConsumerStatefulWidget {
  const BarcodeScanScreen({super.key, required this.meal, required this.day});
  final Meal meal;
  final DateTime day;

  @override
  ConsumerState<BarcodeScanScreen> createState() => _BarcodeScanScreenState();
}

class _BarcodeScanScreenState extends ConsumerState<BarcodeScanScreen> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.upcA, BarcodeFormat.upcE],
  );
  bool _busy = false;
  String? _message;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    final code = capture.barcodes.map((b) => b.rawValue).whereType<String>().firstOrNull;
    if (code == null || _busy) return;
    setState(() {
      _busy = true;
      _message = 'Looking up $code …';
    });
    await _controller.stop();
    try {
      final r = await ref.read(lookupBarcodeProvider)(code);
      if (!mounted) return;
      final header = Padding(
        padding: const EdgeInsets.only(top: 18),
        child: Text(
          '▥ $code · ${r.source == ScanSource.myFoods ? 'my foods' : 'Open Food Facts'}',
          style: AppText.tiny(context.c),
        ),
      );
      final added = r.food == null
          ? await Routes.push<bool>(context, FoodEditorScreen(initialBarcode: code, logTo: (widget.meal, widget.day)))
          : await Routes.push<bool>(
              context,
              PortionScreen.food(food: r.food!, meal: widget.meal, day: widget.day, header: header),
            );
      if (added == true && mounted) {
        Navigator.pop(context, true);
        return;
      }
      if (r.food == null && mounted) setState(() => _message = 'Not found on Open Food Facts.');
    } catch (e) {
      if (mounted) setState(() => _message = ExceptionMapper.message(e));
    }
    if (mounted) {
      setState(() => _busy = false);
      await _controller.start();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return CalmScaffold(
      top: const TopRow(left: CloseLink(), center: Text('Scan barcode'), right: SizedBox(width: 12)),
      bottom: OutlinePill(
        'Enter manually',
        onPressed: () async {
          final added = await Routes.push<bool>(context, FoodEditorScreen(logTo: (widget.meal, widget.day)));
          if (added == true && context.mounted) Navigator.pop(context, true);
        },
      ),
      children: [
        const SizedBox(height: 30),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 1,
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(controller: _controller, onDetect: _onDetect),
                Center(
                  child: Container(
                    width: 220,
                    height: 120,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.white.withValues(alpha: 0.8)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SubText(
          _message ?? 'Point the camera at the barcode. Looked up on Open Food Facts, no account needed.',
          top: 16,
          align: TextAlign.center,
        ),
        if (_busy)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 1.5, color: c.accent),
              ),
            ),
          ),
      ],
    );
  }
}
