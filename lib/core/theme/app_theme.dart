import 'package:flutter/material.dart';

/// Semantic color tokens that automatically adapt between Light and Dark themes.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.scaffoldBg,
    required this.surface,
    required this.surfaceSubtle,
    required this.cardBorder,
    required this.divider,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.highlightBg,
    required this.highlightBorder,
    required this.highlightAccent,
    required this.highlightText,
    required this.highlightBadgeBg,
    required this.activeBg,
    required this.activeText,
    required this.inactiveBg,
    required this.inactiveText,
    required this.danger,
    required this.dangerBg,
    required this.shadowColor,
  });

  final Color scaffoldBg;
  final Color surface;
  final Color surfaceSubtle;
  final Color cardBorder;
  final Color divider;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;

  // Green highlight tokens (active employees with > 5 completed years)
  final Color highlightBg;
  final Color highlightBorder;
  final Color highlightAccent;
  final Color highlightText;
  final Color highlightBadgeBg;

  // Status badges
  final Color activeBg;
  final Color activeText;
  final Color inactiveBg;
  final Color inactiveText;
  final Color danger;
  final Color dangerBg;
  final Color shadowColor;

  static const AppColors light = AppColors(
    scaffoldBg: Color(0xFFF3F6FA),
    surface: Colors.white,
    surfaceSubtle: Color(0xFFF1F5F9),
    cardBorder: Color(0xFFE2E8F0),
    divider: Color(0xFFEAF0F6),
    textPrimary: Color(0xFF0F172A),
    textSecondary: Color(0xFF475569),
    textMuted: Color(0xFF64748B),
    primary: Color(0xFF1E3A5F),
    highlightBg: Color(0xFFECFDF5),
    highlightBorder: Color(0xFF10B981),
    highlightAccent: Color(0xFF059669),
    highlightText: Color(0xFF065F46),
    highlightBadgeBg: Color(0xFFD1FAE5),
    activeBg: Color(0xFFE0F2FE),
    activeText: Color(0xFF0369A1),
    inactiveBg: Color(0xFFF1F5F9),
    inactiveText: Color(0xFF64748B),
    danger: Color(0xFFDC2626),
    dangerBg: Color(0xFFFEF2F2),
    shadowColor: Color(0x140F172A),
  );

  static const AppColors dark = AppColors(
    scaffoldBg: Color(0xFF0B1220),
    surface: Color(0xFF131C2E),
    surfaceSubtle: Color(0xFF1C273D),
    cardBorder: Color(0xFF24324A),
    divider: Color(0xFF1E2B42),
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFFCBD5E1),
    textMuted: Color(0xFF94A3B8),
    primary: Color(0xFF60A5FA),
    highlightBg: Color(0xFF0A2A20),
    highlightBorder: Color(0xFF10B981),
    highlightAccent: Color(0xFF10B981),
    highlightText: Color(0xFF6EE7B7),
    highlightBadgeBg: Color(0xFF064E3B),
    activeBg: Color(0xFF0C2D48),
    activeText: Color(0xFF7DD3FC),
    inactiveBg: Color(0xFF1E293B),
    inactiveText: Color(0xFF94A3B8),
    danger: Color(0xFFF87171),
    dangerBg: Color(0xFF3A161A),
    shadowColor: Color(0x55000000),
  );

  @override
  AppColors copyWith({
    Color? scaffoldBg,
    Color? surface,
    Color? surfaceSubtle,
    Color? cardBorder,
    Color? divider,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? highlightBg,
    Color? highlightBorder,
    Color? highlightAccent,
    Color? highlightText,
    Color? highlightBadgeBg,
    Color? activeBg,
    Color? activeText,
    Color? inactiveBg,
    Color? inactiveText,
    Color? danger,
    Color? dangerBg,
    Color? shadowColor,
  }) {
    return AppColors(
      scaffoldBg: scaffoldBg ?? this.scaffoldBg,
      surface: surface ?? this.surface,
      surfaceSubtle: surfaceSubtle ?? this.surfaceSubtle,
      cardBorder: cardBorder ?? this.cardBorder,
      divider: divider ?? this.divider,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      highlightBg: highlightBg ?? this.highlightBg,
      highlightBorder: highlightBorder ?? this.highlightBorder,
      highlightAccent: highlightAccent ?? this.highlightAccent,
      highlightText: highlightText ?? this.highlightText,
      highlightBadgeBg: highlightBadgeBg ?? this.highlightBadgeBg,
      activeBg: activeBg ?? this.activeBg,
      activeText: activeText ?? this.activeText,
      inactiveBg: inactiveBg ?? this.inactiveBg,
      inactiveText: inactiveText ?? this.inactiveText,
      danger: danger ?? this.danger,
      dangerBg: dangerBg ?? this.dangerBg,
      shadowColor: shadowColor ?? this.shadowColor,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      scaffoldBg: Color.lerp(scaffoldBg, other.scaffoldBg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSubtle: Color.lerp(surfaceSubtle, other.surfaceSubtle, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      highlightBg: Color.lerp(highlightBg, other.highlightBg, t)!,
      highlightBorder: Color.lerp(highlightBorder, other.highlightBorder, t)!,
      highlightAccent: Color.lerp(highlightAccent, other.highlightAccent, t)!,
      highlightText: Color.lerp(highlightText, other.highlightText, t)!,
      highlightBadgeBg:
          Color.lerp(highlightBadgeBg, other.highlightBadgeBg, t)!,
      activeBg: Color.lerp(activeBg, other.activeBg, t)!,
      activeText: Color.lerp(activeText, other.activeText, t)!,
      inactiveBg: Color.lerp(inactiveBg, other.inactiveBg, t)!,
      inactiveText: Color.lerp(inactiveText, other.inactiveText, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerBg: Color.lerp(dangerBg, other.dangerBg, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get appColors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}

/// Application themes (Light & Dark Material 3) plus static brand tokens.
class AppTheme {
  AppTheme._();

  // Brand constants (also used on always-dark gradient hero headers & splash)
  static const Color primary = Color(0xFF1E3A5F);
  static const Color heroMid = Color(0xFF155E63);
  static const Color highlightAccent = Color(0xFF059669);
  static const Color highlightBg = Color(0xFFECFDF5);
  static const Color highlightBorder = Color(0xFF10B981);
  static const Color highlightText = Color(0xFF065F46);
  static const Color highlightBadgeBg = Color(0xFFD1FAE5);
  static const Color danger = Color(0xFFDC2626);

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        colors: AppColors.light,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        colors: AppColors.dark,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColors colors,
  }) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primary,
      brightness: brightness,
      surface: colors.surface,
      primary: colors.primary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.scaffoldBg,
      extensions: [colors],
      dividerColor: colors.divider,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.surface,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: colors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: colors.cardBorder),
        ),
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.highlightAccent, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.danger, width: 1.6),
        ),
        labelStyle: TextStyle(color: colors.textSecondary),
        hintStyle: TextStyle(color: colors.textMuted),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.primary,
          foregroundColor: brightness == Brightness.dark
              ? const Color(0xFF0B1220)
              : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.cardBorder),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.primary.withValues(alpha: 0.14),
        side: BorderSide(color: colors.cardBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: colors.textSecondary,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: highlightAccent,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.fixed,
        contentTextStyle: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.white,
        ),
      ),
    );
  }
}
