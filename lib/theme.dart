// The design system, the same one the web client uses: Catppuccin colors
// (Mocha with Mauve in the dark, Latte with Peach in the light) and Apple's
// Human Interface Guidelines for everything else. Names match the CSS tokens
// in webclient/src/routes/+layout.svelte.

import 'package:flutter/material.dart';
import 'package:wiseless_icons/wiseless_icons.dart';

@immutable
class Palette extends ThemeExtension<Palette> {
  const Palette({
    required this.bg,
    required this.sidebar,
    required this.window,
    required this.cell,
    required this.text,
    required this.muted,
    required this.tertiary,
    required this.fill,
    required this.separator,
    required this.accent,
    required this.accentText,
    required this.onAccent,
    required this.speaking,
    required this.warning,
    required this.error,
    required this.onError,
  });

  final Color bg;
  final Color sidebar;
  final Color window;
  final Color cell;
  final Color text;
  final Color muted;
  final Color tertiary;
  final Color fill;
  final Color separator;
  final Color accent;

  /// [accent] dark enough for words on a light background.
  final Color accentText;
  final Color onAccent;
  final Color speaking;

  /// Yellow, between the green of [speaking] and [error]'s red.
  final Color warning;
  final Color error;
  final Color onError;

  static const dark = Palette(
    bg: Color(0xFF1E1E2E),
    sidebar: Color(0xFF181825),
    window: Color(0xFF11111B),
    cell: Color(0xFF232334),
    text: Color(0xFFCDD6F4),
    muted: Color(0xFFA6ADC8),
    tertiary: Color(0xFF7F849C),
    fill: Color(0x339399B2),
    separator: Color(0x299399B2),
    accent: Color(0xFFCBA6F7),
    accentText: Color(0xFFCBA6F7),
    onAccent: Color(0xFF11111B),
    speaking: Color(0xFFA6E3A1),
    warning: Color(0xFFF9E2AF),
    error: Color(0xFFF38BA8),
    onError: Color(0xFF11111B),
  );

  static const light = Palette(
    bg: Color(0xFFEFF1F5),
    sidebar: Color(0xFFE6E9EF),
    window: Color(0xFFDCE0E8),
    cell: Color(0xFFF6F7F9),
    text: Color(0xFF4C4F69),
    muted: Color(0xFF5C5F77),
    tertiary: Color(0xFF7C7F93),
    fill: Color(0x246C6F85),
    separator: Color(0x336C6F85),
    accent: Color(0xFFFE640B),
    accentText: Color(0xFFC4500D),
    onAccent: Color(0xFF1E1E2E),
    speaking: Color(0xFF40A02B),
    warning: Color(0xFFDF8E1D),
    error: Color(0xFFD20F39),
    onError: Color(0xFFFFFFFF),
  );

  @override
  Palette copyWith({
    Color? text,
    Color? muted,
    Color? accentText,
    Color? error,
  }) => Palette(
    bg: bg,
    sidebar: sidebar,
    window: window,
    cell: cell,
    text: text ?? this.text,
    muted: muted ?? this.muted,
    tertiary: tertiary,
    fill: fill,
    separator: separator,
    accent: accent,
    accentText: accentText ?? this.accentText,
    onAccent: onAccent,
    speaking: speaking,
    warning: warning,
    error: error ?? this.error,
    onError: onError,
  );

  @override
  Palette lerp(Palette? other, double t) => t < 0.5 ? this : (other ?? this);
}

/// Tests that draw real letters name their fonts here: a system finds its own.
@visibleForTesting
ThemeData Function(ThemeData theme) withFonts = (theme) => theme;

ThemeData themeFor(Brightness brightness, {Palette? colors}) {
  final palette =
      colors ?? (brightness == Brightness.dark ? Palette.dark : Palette.light);
  return withFonts(
    ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: palette.bg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.accent,
        brightness: brightness,
        primary: palette.accent,
        onPrimary: palette.onAccent,
        surface: palette.bg,
        onSurface: palette.text,
        // Menus, dialogs, switches and fields take these; from the seed they
        // come out tinted with the accent.
        onSurfaceVariant: palette.muted,
        surfaceContainerLowest: palette.cell,
        surfaceContainerLow: palette.cell,
        surfaceContainer: palette.cell,
        surfaceContainerHigh: palette.cell,
        surfaceContainerHighest: palette.sidebar,
        outline: palette.tertiary,
        outlineVariant: palette.separator,
        error: palette.error,
        onError: palette.onError,
      ),
      // No ink splashes: HIG controls highlight, they don't ripple.
      splashFactory: NoSplash.splashFactory,
      // Capsule buttons: the prominent one tinted, the rest gray, as on the web.
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.onAccent,
          disabledBackgroundColor: palette.fill,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: palette.fill,
          foregroundColor: palette.text,
          side: BorderSide.none,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.accentText,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
      // Text fields: a quiet fill and no border; focus shows where you type.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.fill,
        hintStyle: TextStyle(color: palette.tertiary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(
            color: palette.accent.withValues(alpha: 0.6),
            width: 2,
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.separator, width: 0.5),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.cell,
        contentTextStyle: TextStyle(color: palette.text, fontSize: 14),
        actionTextColor: palette.accentText,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.separator, width: 0.5),
        ),
      ),
      // What Flutter's own bars draw, as on the Licences page.
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) =>
            const WiselessIcon(WiselessIcons.arrowLeft),
        closeButtonIconBuilder: (_) => const WiselessIcon(WiselessIcons.x),
      ),
      dividerColor: palette.separator,
      extensions: [palette],
    ),
  );
}

extension PaletteOf on BuildContext {
  Palette get palette => Theme.of(this).extension<Palette>()!;
}
