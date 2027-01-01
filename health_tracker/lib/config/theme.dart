import 'package:flutter/material.dart';

/// Design tokens of the locked "07 · Calm Timeline" design (docs/Filestructure.md §7).
@immutable
final class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bg,
    required this.text,
    required this.mute,
    required this.line,
    required this.accent,
    required this.soft,
    required this.warn,
    required this.amber,
  });

  final Color bg;
  final Color text;
  final Color mute;
  final Color line;
  final Color accent;
  final Color soft;
  final Color warn;
  final Color amber;

  static const light = AppColors(
    bg: Color(0xFFFBFCFC),
    text: Color(0xFF15201E),
    mute: Color(0xFF8A9694),
    line: Color(0xFFE6EAE9),
    accent: Color(0xFF0F9D8A),
    soft: Color(0xFFE3F4F1),
    warn: Color(0xFFE0684B),
    amber: Color(0xFFE3A23B),
  );

  static const dark = AppColors(
    bg: Color(0xFF121817),
    text: Color(0xFFE8EFED),
    mute: Color(0xFF76837F),
    line: Color(0xFF222B2A),
    accent: Color(0xFF3DD6C0),
    soft: Color(0xFF163430),
    warn: Color(0xFFFF8A6C),
    amber: Color(0xFFF0B45A),
  );

  bool get _isDark => bg.computeLuminance() < 0.5;

  // Data colours of the Train tab, chosen per theme. The order legs, push, pull, core, cardio is checked for colour
  // blindness (docs/Filestructure.md §7): don't swap single values.
  Color get legs => Color(_isDark ? 0xFF338CED : 0xFF257DE0);
  Color get push => Color(_isDark ? 0xFFE24D8B : 0xFFEE7FAC);
  Color get pull => Color(_isDark ? 0xFF9887EF : 0xFF6A4CE2);
  Color get core => Color(_isDark ? 0xFFD28E05 : 0xFFF2A600);
  Color get cardio => Color(_isDark ? 0xFF00A888 : 0xFF00B894);

  /// Burned energy, only as light to strong shades.
  Color get burn => Color(_isDark ? 0xFFE76624 : 0xFFF47230);

  /// "Under target" tile colour of the month heat map: accent mixed into line.
  Color get under => Color.lerp(line, accent, 0.35)!;

  @override
  AppColors copyWith({
    Color? bg,
    Color? text,
    Color? mute,
    Color? line,
    Color? accent,
    Color? soft,
    Color? warn,
    Color? amber,
  }) => AppColors(
    bg: bg ?? this.bg,
    text: text ?? this.text,
    mute: mute ?? this.mute,
    line: line ?? this.line,
    accent: accent ?? this.accent,
    soft: soft ?? this.soft,
    warn: warn ?? this.warn,
    amber: amber ?? this.amber,
  );

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bg: Color.lerp(bg, other.bg, t)!,
      text: Color.lerp(text, other.text, t)!,
      mute: Color.lerp(mute, other.mute, t)!,
      line: Color.lerp(line, other.line, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      soft: Color.lerp(soft, other.soft, t)!,
      warn: Color.lerp(warn, other.warn, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
    );
  }
}

/// Type scale from the mockups.
abstract final class AppText {
  static const family = 'Inter';

  static TextStyle hero(AppColors c) =>
      TextStyle(fontSize: 64, fontWeight: FontWeight.w300, letterSpacing: -2.5, height: 1, color: c.text);
  static TextStyle big(AppColors c) =>
      TextStyle(fontSize: 46, fontWeight: FontWeight.w300, letterSpacing: -1.5, height: 1, color: c.text);
  static TextStyle title(AppColors c) =>
      TextStyle(fontSize: 28, fontWeight: FontWeight.w400, letterSpacing: -0.5, color: c.text);
  static TextStyle heading(AppColors c) => TextStyle(fontSize: 20, fontWeight: FontWeight.w400, color: c.text);
  static TextStyle stat(AppColors c) => TextStyle(fontSize: 22, fontWeight: FontWeight.w400, color: c.text);
  static TextStyle body(AppColors c) => TextStyle(fontSize: 15, color: c.text);
  static TextStyle label(AppColors c) => TextStyle(fontSize: 14, color: c.mute);
  static TextStyle small(AppColors c) => TextStyle(fontSize: 13, color: c.mute, height: 1.45);
  static TextStyle tiny(AppColors c) => TextStyle(fontSize: 12, color: c.mute);
  static TextStyle caption(AppColors c) => TextStyle(fontSize: 11, color: c.mute, letterSpacing: 0.3);

  /// Labels of round action buttons: the symbol says it, the text only helps.
  static TextStyle hint(AppColors c) => TextStyle(fontSize: 11, color: Color.lerp(c.mute, c.bg, 0.3));
  static TextStyle section(AppColors c) =>
      TextStyle(fontSize: 11, color: c.mute, letterSpacing: 1, fontWeight: FontWeight.w400);
  static TextStyle link(AppColors c) => TextStyle(fontSize: 14, color: c.accent, fontWeight: FontWeight.w500);
}

abstract final class AppTheme {
  static ThemeData get light => _build(AppColors.light, Brightness.light);
  static ThemeData get dark => _build(AppColors.dark, Brightness.dark);

  static ThemeData _build(AppColors c, Brightness b) {
    final scheme = ColorScheme(
      brightness: b,
      primary: c.accent,
      onPrimary: c.bg,
      secondary: c.accent,
      onSecondary: c.bg,
      error: c.warn,
      onError: c.bg,
      surface: c.bg,
      onSurface: c.text,
      surfaceContainerHighest: c.line,
      outline: c.line,
      outlineVariant: c.line,
    );
    final base = ThemeData(brightness: b, useMaterial3: true, colorScheme: scheme, fontFamily: AppText.family);
    return base.copyWith(
      scaffoldBackgroundColor: c.bg,
      canvasColor: c.bg,
      dividerColor: c.line,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: [c],
      textTheme: base.textTheme.apply(bodyColor: c.text, displayColor: c.text, fontFamily: AppText.family),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accent,
        selectionColor: c.accent.withValues(alpha: 0.25),
        selectionHandleColor: c.accent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
        border: UnderlineInputBorder(borderSide: BorderSide(color: c.line)),
        enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: c.line)),
        focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: c.accent, width: 1.5)),
        hintStyle: TextStyle(color: c.mute),
        labelStyle: TextStyle(color: c.mute, fontSize: 13),
        floatingLabelStyle: TextStyle(color: c.mute, fontSize: 13),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.bg,
        modalBackgroundColor: c.bg,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
        showDragHandle: true,
        dragHandleColor: c.line,
        dragHandleSize: const Size(36, 4),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: c.bg,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.text,
        contentTextStyle: TextStyle(color: c.bg, fontFamily: AppText.family),
        behavior: SnackBarBehavior.floating,
      ),
      datePickerTheme: DatePickerThemeData(backgroundColor: c.bg, surfaceTintColor: Colors.transparent),
      textButtonTheme: TextButtonThemeData(style: TextButton.styleFrom(foregroundColor: c.accent)),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
      ),
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColors get c => Theme.of(this).extension<AppColors>()!;
}
