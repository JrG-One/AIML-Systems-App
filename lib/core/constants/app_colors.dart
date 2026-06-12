import 'dart:ui';

/// Central color palette for the AIMLSystems 2026 app.
///
/// Deep dark mode base with neon accent gradients following the
/// conference branding guidelines.
class AppColors {
  AppColors._();

  // ── Base Background ──────────────────────────────────────────────
  static const Color background = Color(0xFF0B0D17);
  static const Color surface = Color(0xFF111425);
  static const Color surfaceLight = Color(0xFF1A1D32);
  static const Color cardBackground = Color(0x1AFFFFFF); // 10% white

  // ── Glass / Overlay ──────────────────────────────────────────────
  static const Color glassBorder = Color(0x33FFFFFF); // 20% white
  static const Color glassBackground = Color(0x0DFFFFFF); // 5% white
  static const Color glassFill = Color(0x1AFFFFFF); // 10% white
  static const Color overlayDark = Color(0x80000000); // 50% black

  // ── Neon Accents ─────────────────────────────────────────────────
  static const Color neonCyan = Color(0xFF00E5FF);
  static const Color neonPink = Color(0xFFFF2A85);
  static const Color neonOrange = Color(0xFFFF7A00);

  // ── Neon Glow Variants (lower opacity for glows / shadows) ──────
  static const Color neonCyanGlow = Color(0x4D00E5FF); // 30%
  static const Color neonPinkGlow = Color(0x4DFF2A85);
  static const Color neonOrangeGlow = Color(0x4DFF7A00);

  // ── Text ─────────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xB3FFFFFF); // 70%
  static const Color textTertiary = Color(0x80FFFFFF); // 50%
  static const Color textHint = Color(0x4DFFFFFF); // 30%

  // ── Status ───────────────────────────────────────────────────────
  static const Color success = Color(0xFF00E676);
  static const Color warning = Color(0xFFFFD740);
  static const Color error = Color(0xFFFF5252);
  static const Color info = Color(0xFF448AFF);

  // ── Gradients ────────────────────────────────────────────────────
  static const List<Color> primaryGradient = [neonCyan, neonPink];
  static const List<Color> secondaryGradient = [neonPink, neonOrange];
  static const List<Color> accentGradient = [neonCyan, neonOrange];
  static const List<Color> surfaceGradient = [
    Color(0xFF111425),
    Color(0xFF0B0D17),
  ];
}
