import 'package:flutter/widgets.dart';

/// Responsive sizing helpers. The design is drawn for a 360 dp wide phone.
abstract final class Adaptives {
  static const designWidth = 360.0;

  static bool isCompact(BuildContext context) => MediaQuery.sizeOf(context).width < 340;

  /// Scales a hero font size down on very narrow screens.
  static double hero(BuildContext context, double size) =>
      isCompact(context) ? size * MediaQuery.sizeOf(context).width / designWidth : size;
}
