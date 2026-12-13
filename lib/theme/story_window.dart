import 'package:flutter/material.dart';

import '../models/series.dart';
import 'app_theme.dart';

/// The home screen's "story window" look: the night-and-lantern palette the
/// hero, the bedtime screen and the tab bar share, whichever theme is on.
abstract final class StoryWindow {
  static const night = Color(0xFF0B1736);
  static const night2 = Color(0xFF142A5C);
  static const nightText = Color(0xFFC8D2EE);
  static const nightMuted = Color(0xFF8FA0C8);
  static const lantern = Color(0xFFF5B942);
  static const lanternSoft = Color(0xFFFFD98A);

  /// One colour pair per value, used for the round value stickers.
  static const valueRing = <String, (Color, Color)>{
    'kindness': (Color(0xFFFF7A9C), Color(0xFFD6336C)),
    'honesty': (Color(0xFF7FB0FF), Color(0xFF3B62C9)),
    'patience': (Color(0xFF7ED6A5), Color(0xFF2D9A5F)),
    'gratitude': (Color(0xFFFFD36B), Color(0xFFE0960F)),
    'respect': (Color(0xFFB9A2FF), Color(0xFF6D4FD1)),
    'fairness': (Color(0xFFFFB38A), Color(0xFFD9661F)),
  };

  /// The value a moral series teaches, from its cover file name.
  static String? valueOf(Series series) {
    final file = series.coverAsset.split('/').last;
    final key = file.split('.').first;
    return valueRing.containsKey(key) ? key : null;
  }
}

/// English or Urdu copy for the screens that follow the language switch.
extension UrduCopy on StoryLanguage {
  bool get isUrdu => this == StoryLanguage.urdu;

  String pick(String english, String urdu) => isUrdu ? urdu : english;

  TextDirection get direction => isUrdu ? TextDirection.rtl : TextDirection.ltr;
}

/// Type for the story-window screens. Urdu gets taller lines and no
/// letter-spacing, which would pull Nastaleeq's joined letters apart.
abstract final class StoryType {
  static TextStyle title(
    StoryLanguage language, {
    double size = 34,
    Color color = Colors.white,
  }) => language.isUrdu
      ? AppTheme.urdu(
          size: size,
          weight: FontWeight.w700,
          color: color,
          height: 1.7,
        )
      : AppTheme.headline(
          size: size,
          color: color,
        ).copyWith(height: 1.0, letterSpacing: -size * 0.035);

  static TextStyle heading(
    StoryLanguage language, {
    double size = 18,
    required Color color,
  }) => language.isUrdu
      ? AppTheme.urdu(
          size: size + 1,
          weight: FontWeight.w700,
          color: color,
          height: 1.8,
        )
      : AppTheme.headline(
          size: size,
          color: color,
        ).copyWith(letterSpacing: -size * 0.02);

  static TextStyle label(
    StoryLanguage language, {
    double size = 13,
    FontWeight weight = FontWeight.w600,
    required Color color,
  }) => language.isUrdu
      ? AppTheme.urdu(size: size + 1, weight: weight, color: color, height: 1.8)
      // Only Regular..Bold are bundled (assets/google_fonts), and runtime
      // fetching is off, so anything heavier would throw. Cap at Bold.
      : AppTheme.body(
          size: size,
          weight: weight.value > FontWeight.w700.value
              ? FontWeight.w700
              : weight,
          color: color,
        );
}

/// "Ep 3 · The Blue Thread" / "قسط 3 · …" → just the episode's own name.
String episodeName(String title) =>
    title.replaceFirst(RegExp(r'^(Ep|قسط)\s*\d+\s*·\s*'), '');

/// The episode number in a title, or null.
int? episodeNumber(String title) {
  final m = RegExp(r'^(?:Ep|قسط)\s*(\d+)').firstMatch(title);
  return m == null ? null : int.tryParse(m.group(1)!);
}
