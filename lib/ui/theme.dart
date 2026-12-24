import 'package:flutter/material.dart';

/// Colour tokens of the approved redesign (~/design-refs/mockup). Contrast was checked there: text on [tealTint] uses
/// [tealText] (4.9:1), white on [teal] passes AA (4.75:1), inputs use [outline] (3.46:1 on white).
abstract final class Palette {
  static const bg = Color(0xFFF6F8F8);
  static const surface = Colors.white;
  static const hairline = Color(0xFFE3E8E7);
  static const ink = Color(0xFF0F1A19);
  static const muted = Color(0xFF5B6B69);
  static const outline = Color(0xFF7E8D8A);
  static const brand = Color(0xFF3E9C93); // ibirapay.com --accent (marks, not text on white)
  static const teal = Color(0xFF2F7F77); // filled buttons, selected borders
  static const tealText = Color(0xFF2A736C);
  static const tealTint = Color(0xFFE6F3F1);
  static const danger = Color(0xFFB3261E);
  static const dangerTint = Color(0xFFFBEAE9);
  static const warn = Color(0xFF8A5A00);
  static const warnTint = Color(0xFFFFF4DC);
  static const yellow = Color(0xFFFFC928); // keypad backspace
  static const tile = Color(0xFF0F1315); // logo tile
}

const _radius = 16.0;
final _shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(_radius));

/// Light, flat: hairline borders instead of shadows (cheap on the M3), 52 dp buttons, tabular money figures.
ThemeData appTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: Palette.brand).copyWith(
    primary: Palette.teal,
    onPrimary: Colors.white,
    primaryContainer: Palette.tealTint,
    onPrimaryContainer: Palette.tealText,
    secondaryContainer: Palette.tealTint,
    onSecondaryContainer: Palette.tealText,
    error: Palette.danger,
    errorContainer: Palette.dangerTint,
    onErrorContainer: Palette.danger,
    surface: Palette.surface,
    onSurface: Palette.ink,
    onSurfaceVariant: Palette.muted,
    outline: Palette.outline,
    outlineVariant: Palette.hairline,
  );
  final base = ThemeData(colorScheme: scheme, scaffoldBackgroundColor: Palette.bg);
  const button = Size(64, 52);
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: Palette.bg,
      foregroundColor: Palette.ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: base.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, color: Palette.ink),
    ),
    cardTheme: CardThemeData(
      color: Palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: const BorderSide(color: Palette.hairline),
      ),
    ),
    dividerTheme: const DividerThemeData(color: Palette.hairline, space: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: button, shape: _shape),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: button,
        shape: _shape,
        backgroundColor: Palette.surface,
        side: const BorderSide(color: Palette.hairline),
        foregroundColor: Palette.ink,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: Palette.tealText),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Palette.surface,
      selectedColor: Palette.tealTint,
      side: const BorderSide(color: Palette.hairline),
      shape: const StadiumBorder(),
      // from the text theme, so the chips keep the app font and size
      labelStyle: base.textTheme.labelLarge?.copyWith(color: Palette.ink, fontWeight: FontWeight.w500),
      secondaryLabelStyle: base.textTheme.labelLarge?.copyWith(color: Palette.tealText, fontWeight: FontWeight.w600),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Palette.surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Palette.outline),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: Palette.surface, shape: _shape),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Palette.surface,
      showDragHandle: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    ),
    listTileTheme: const ListTileThemeData(iconColor: Palette.ink),
  );
}

/// From this width the till gets its desktop layout (two panes, dialogs instead of sheets); the rail starts at 600.
const kDesktopWide = 900.0;
bool isDesktopWide(BuildContext c) => MediaQuery.sizeOf(c).width >= kDesktopWide;

/// Money and counts line up in columns.
const tabular = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
