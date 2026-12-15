import 'package:material_ui/material_ui.dart';

/// Three visual directions for the M0 design review.
///
/// These are deliberately not wired into the app yet; the chosen direction
/// becomes the design system in M1.
class ThemeDirection {
  const ThemeDirection({
    required this.id,
    required this.name,
    required this.tagline,
    required this.personality,
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentAlt,
    required this.paper,
    required this.ink,
    required this.radius,
    required this.isDark,
  });

  final String id;
  final String name;
  final String tagline;
  final String personality;

  final Color background;
  final Color surface;
  final Color surfaceAlt;
  final Color border;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentAlt;
  final Color paper;
  final Color ink;

  final double radius;
  final bool isDark;

  ThemeData theme() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: accent,
          brightness: isDark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: accent,
          onPrimary: isDark ? AppInk.dark : AppInk.light,
          surface: surface,
          onSurface: text,
          outline: border,
        );
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'DroidSansFallback',
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: text,
          letterSpacing: -0.4,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: text,
        ),
        bodyMedium: TextStyle(fontSize: 12, color: muted, height: 1.4),
        labelLarge: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }
}

abstract final class AppInk {
  static const dark = Color(0xFF12110E);
  static const light = Color(0xFFF7F2E8);
}

const stageDark = ThemeDirection(
  id: 'stage-dark',
  name: 'A · 深色舞台',
  tagline: '灯暗下来，谱亮起来',
  personality: '高对比、低干扰、暖金强调；演出场景优先，控件大、边界硬。',
  background: Color(0xFF0B0D0F),
  surface: Color(0xFF14181C),
  surfaceAlt: Color(0xFF1D2329),
  border: Color(0xFF2C343C),
  text: Color(0xFFF2EEE6),
  muted: Color(0xFFA9A196),
  accent: Color(0xFFE7B45B),
  accentAlt: Color(0xFF6EE7C8),
  paper: Color(0xFFF6EFDF),
  ink: Color(0xFF1B1A17),
  radius: 14,
  isDark: true,
);

const paperPractice = ThemeDirection(
  id: 'paper-practice',
  name: 'B · 纸感练习',
  tagline: '像翻开一页纸谱',
  personality: '米白纸感、墨色文字、朱砂强调；练习与打印场景优先，长时间阅读更轻。',
  background: Color(0xFFF2EBDD),
  surface: Color(0xFFFAF5EA),
  surfaceAlt: Color(0xFFE9DFCC),
  border: Color(0xFFD8CCB6),
  text: Color(0xFF27231D),
  muted: Color(0xFF6F665A),
  accent: Color(0xFFC6543F),
  accentAlt: Color(0xFF2F6F62),
  paper: Color(0xFFFFFDF7),
  ink: Color(0xFF24211B),
  radius: 10,
  isDark: false,
);

const neutralTool = ThemeDirection(
  id: 'neutral-tool',
  name: 'C · 中性工具',
  tagline: '把注意力留给谱面',
  personality: '石墨灰、冷青强调、信息密度高；像专业音频工具，桌面与平板优先。',
  background: Color(0xFF15181B),
  surface: Color(0xFF1F2428),
  surfaceAlt: Color(0xFF2A3035),
  border: Color(0xFF364048),
  text: Color(0xFFE8EEF2),
  muted: Color(0xFF9AA6AF),
  accent: Color(0xFF5CC8FF),
  accentAlt: Color(0xFFB8E986),
  paper: Color(0xFFE8E4D9),
  ink: Color(0xFF1C1F21),
  radius: 8,
  isDark: true,
);

const themeDirections = <ThemeDirection>[stageDark, paperPractice, neutralTool];
