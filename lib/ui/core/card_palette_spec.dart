import 'package:material_ui/material_ui.dart';

import '../../domain/models/app_models.dart';

class CardPaletteSpec {
  const CardPaletteSpec({
    required this.palette,
    required this.isDark,
    required this.background,
    this.backgroundGradient,
    required this.surfaceBox,
    required this.border,
    required this.primary,
    required this.secondary,
    required this.mutedBar,
    required this.badgeBg,
    required this.badgeBorder,
    required this.badgeFg,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.swatchColor,
  });

  final CardPalette palette;
  final bool isDark;
  final Color background;
  final Gradient? backgroundGradient;
  final Color surfaceBox;
  final Color border;
  final Color primary;
  final Color secondary;
  final Color mutedBar;
  final Color badgeBg;
  final Color badgeBorder;
  final Color badgeFg;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color swatchColor;

  static CardPaletteSpec of(CardPalette palette) => switch (palette) {
    // 1. Oxford Navy & Coral (NEJM / Economist Editorial)
    CardPalette.oxfordNavy => const CardPaletteSpec(
      palette: CardPalette.oxfordNavy,
      isDark: false,
      background: Color(0xFFF7F9FC),
      surfaceBox: Color(0xFFFFFFFF),
      border: Color(0xFFDCE4EE),
      primary: Color(0xFF1B3A6B),
      secondary: Color(0xFFD45B4B),
      mutedBar: Color(0xFFAEC0D8),
      badgeBg: Color(0xFFE8EFF9),
      badgeBorder: Color(0xFFC5D7EE),
      badgeFg: Color(0xFF1B3A6B),
      ink: Color(0xFF121F33),
      inkSecondary: Color(0xFF475870),
      inkMuted: Color(0xFF7A8BA3),
      swatchColor: Color(0xFF1B3A6B),
    ),

    // 2. Lancet Burgundy & Warm Gold (The Lancet / Nature Medicine)
    CardPalette.lancetBurgundy => const CardPaletteSpec(
      palette: CardPalette.lancetBurgundy,
      isDark: false,
      background: Color(0xFFFCF7F6),
      surfaceBox: Color(0xFFFFFFFF),
      border: Color(0xFFECDCD9),
      primary: Color(0xFF83273A),
      secondary: Color(0xFFC78A38),
      mutedBar: Color(0xFFD6B2B9),
      badgeBg: Color(0xFFF9E9EC),
      badgeBorder: Color(0xFFEAC8CF),
      badgeFg: Color(0xFF83273A),
      ink: Color(0xFF28151A),
      inkSecondary: Color(0xFF63484F),
      inkMuted: Color(0xFF947880),
      swatchColor: Color(0xFF83273A),
    ),

    // 3. Warm Terracotta & Forest Slate (Modern Health Editorial)
    CardPalette.warmTerracotta => const CardPaletteSpec(
      palette: CardPalette.warmTerracotta,
      isDark: false,
      background: Color(0xFFFDF8F2),
      surfaceBox: Color(0xFFFFFFFF),
      border: Color(0xFFEDE0D1),
      primary: Color(0xFFB8522E),
      secondary: Color(0xFF285950),
      mutedBar: Color(0xFFE0B8A5),
      badgeBg: Color(0xFFFCEEE5),
      badgeBorder: Color(0xFFF1D2BF),
      badgeFg: Color(0xFFB8522E),
      ink: Color(0xFF291A14),
      inkSecondary: Color(0xFF664E43),
      inkMuted: Color(0xFF967E73),
      swatchColor: Color(0xFFB8522E),
    ),

    // 4. Editorial Plum & Dusty Rose (Psychology & Women's Health)
    CardPalette.editorialPlum => const CardPaletteSpec(
      palette: CardPalette.editorialPlum,
      isDark: false,
      background: Color(0xFFFAF7FC),
      surfaceBox: Color(0xFFFFFFFF),
      border: Color(0xFFE7DDEE),
      primary: Color(0xFF563069),
      secondary: Color(0xFFC9647A),
      mutedBar: Color(0xFFC8B4D4),
      badgeBg: Color(0xFFF2E9F8),
      badgeBorder: Color(0xFFDDC8EB),
      badgeFg: Color(0xFF563069),
      ink: Color(0xFF211429),
      inkSecondary: Color(0xFF594766),
      inkMuted: Color(0xFF8B7A96),
      swatchColor: Color(0xFF563069),
    ),

    // 5. Classic Clinical Teal & Amber
    CardPalette.clinicalTeal => const CardPaletteSpec(
      palette: CardPalette.clinicalTeal,
      isDark: false,
      background: Color(0xFFFAF8F3),
      surfaceBox: Color(0xFFFFFFFF),
      border: Color(0xFFE7E2D8),
      primary: Color(0xFF0D5C56),
      secondary: Color(0xFFC87D3B),
      mutedBar: Color(0xFFACC7C2),
      badgeBg: Color(0xFFE4F3F0),
      badgeBorder: Color(0xFFC2E3DC),
      badgeFg: Color(0xFF0D5C56),
      ink: Color(0xFF142422),
      inkSecondary: Color(0xFF495D5A),
      inkMuted: Color(0xFF7D8E8A),
      swatchColor: Color(0xFF0D5C56),
    ),

    // 6. Midnight Obsidian & Champagne Gold (Late-Night 22:00 Threads Card)
    CardPalette.midnightGold => const CardPaletteSpec(
      palette: CardPalette.midnightGold,
      isDark: true,
      background: Color(0xFF141F2E),
      backgroundGradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF121C2B), Color(0xFF1B2B40), Color(0xFF243952)],
      ),
      surfaceBox: Color(0x14FFFFFF),
      border: Color(0x26FFFFFF),
      primary: Color(0xFFF0BE74),
      secondary: Color(0xFF78D6C6),
      mutedBar: Color(0x4D9FB6D1),
      badgeBg: Color(0x22F0BE74),
      badgeBorder: Color(0x42F0BE74),
      badgeFg: Color(0xFFF0BE74),
      ink: Color(0xFFFFFFFF),
      inkSecondary: Color(0xD9FFFFFF),
      inkMuted: Color(0xA6FFFFFF),
      swatchColor: Color(0xFF1B2B40),
    ),
  };
}
