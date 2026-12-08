import 'package:flutter/widgets.dart';

/// Tema warna per level (sama dengan versi web).
class GameTheme {
  const GameTheme({required this.accent, required this.accentDark, required this.ink, required this.background});

  final Color accent;
  final Color accentDark;
  final Color ink;
  final Color background;
}

class GameThemes {
  GameThemes._();

  static const sea = GameTheme(accent: Color(0xFF16A39B), accentDark: Color(0xFF0D6E69), ink: Color(0xFF12345A), background: Color(0xFFBFEAFF));
  static const market = GameTheme(accent: Color(0xFFF08A24), accentDark: Color(0xFFB35D0A), ink: Color(0xFF40240A), background: Color(0xFFFFE6BF));
  static const batik = GameTheme(accent: Color(0xFF2F9E5B), accentDark: Color(0xFF1D6B3C), ink: Color(0xFF3B2410), background: Color(0xFFF6E7CF));
  static const kampung = GameTheme(accent: Color(0xFF3B82F6), accentDark: Color(0xFF1D4ED8), ink: Color(0xFF12345A), background: Color(0xFFCDEBFF));
  static const time = GameTheme(accent: Color(0xFFF59E0B), accentDark: Color(0xFFB45309), ink: Color(0xFF3A2A10), background: Color(0xFFFFE8B8));
  static const hero = GameTheme(accent: Color(0xFF16A34A), accentDark: Color(0xFF15803D), ink: Color(0xFF1F2A1A), background: Color(0xFFFDF3E3));
  static const quake = GameTheme(accent: Color(0xFFF08A24), accentDark: Color(0xFFB35D0A), ink: Color(0xFF2B2B2B), background: Color(0xFFE8F4EA));
  static const flood = GameTheme(accent: Color(0xFF2F80ED), accentDark: Color(0xFF1B5BB5), ink: Color(0xFF12345A), background: Color(0xFFD9ECF7));
  static const home = GameTheme(accent: Color(0xFF5B6EE1), accentDark: Color(0xFF3B4BB0), ink: Color(0xFF1F2547), background: Color(0xFFF3EDE4));
}

/// Memberi akses tema level ke seluruh widget permainan.
class GameThemeScope extends InheritedWidget {
  const GameThemeScope({super.key, required this.theme, required super.child});

  final GameTheme theme;

  static GameTheme of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameThemeScope>()?.theme ?? GameThemes.sea;

  @override
  bool updateShouldNotify(GameThemeScope oldWidget) => oldWidget.theme != theme;
}

/// Warna tetap yang dipakai lintas level.
class GColors {
  GColors._();

  static const gold = Color(0xFFFFD640);
  static const goldDark = Color(0xFFC48600);
  static const goldInk = Color(0xFF5B3B00);
  static const green = Color(0xFF34C26B);
  static const greenBg = Color(0xFFECFFF2);
  static const amber = Color(0xFFF4B63F);
  static const amberBg = Color(0xFFFFF8E6);
  static const red = Color(0xFFE5484D);
  static const cardShadow = Color(0x2917324D);
}

const String gameFont = 'Baloo2';

enum MascotName { cak, ning }
