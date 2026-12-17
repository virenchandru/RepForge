import 'package:flutter/material.dart';

abstract final class AppColors {
  static const electricViolet = Color(0xFF7357E8);
  static const digitalCyan = Color(0xFF48CBE5);
  static const softPink = Color(0xFFE99ACF);
  static const lavender = Color(0xFFB9A8F5);

  static const lightBackground = Color(0xFFF6F5FA);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceSecondary = Color(0xFFF0EDF8);
  static const lightSurfaceTertiary = Color(0xFFE9E5F3);
  static const lightTextPrimary = Color(0xFF191827);
  static const lightTextSecondary = Color(0xFF777387);
  static const lightTextMuted = Color(0xFFA39FB0);
  static const lightBorder = Color(0xFFE6E2EF);
  static const lightDivider = Color(0xFFEEEAF4);

  static const darkBackground = Color(0xFF12111B);
  static const darkSurface = Color(0xFF1C1A29);
  static const darkSurfaceSecondary = Color(0xFF252235);
  static const darkSurfaceTertiary = Color(0xFF302B43);
  static const darkTextPrimary = Color(0xFFF5F2FC);
  static const darkTextSecondary = Color(0xFFB5AFC6);
  static const darkTextMuted = Color(0xFF817B94);
  static const darkBorder = Color(0xFF373249);
  static const darkDivider = Color(0xFF302B40);
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 20.0;
  static const xl = 24.0;
  static const xxl = 32.0;
  static const xxxl = 40.0;
  static const display = 48.0;
}

abstract final class AppRadii {
  static const small = 8.0;
  static const control = 14.0;
  static const card = 18.0;
  static const feature = 24.0;
  static const sheet = 26.0;
}

@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.warning,
    required this.info,
  });

  final Color success;
  final Color warning;
  final Color info;

  @override
  AppSemanticColors copyWith({Color? success, Color? warning, Color? info}) {
    return AppSemanticColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      info: info ?? this.info,
    );
  }

  @override
  AppSemanticColors lerp(covariant AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      info: Color.lerp(info, other.info, t)!,
    );
  }
}

abstract final class AppGradients {
  static LinearGradient primary(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFF8A75F2), Color(0xFFB9A8F5)]
          : const [AppColors.electricViolet, AppColors.lavender],
    );
  }

  static LinearGradient iridescent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFFB978AA), Color(0xFF9D8ADE), Color(0xFF56BBD0)]
          : const [
              AppColors.softPink,
              AppColors.lavender,
              AppColors.digitalCyan,
            ],
    );
  }

  static LinearGradient cool(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFF8A75F2), Color(0xFF65D8EE)]
          : const [AppColors.electricViolet, AppColors.digitalCyan],
    );
  }

  static LinearGradient warmAccent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFFB978AA), Color(0xFFB9A8F5)]
          : const [AppColors.softPink, AppColors.lavender],
    );
  }
}

abstract final class AppTheme {
  static const _lightScheme = ColorScheme.light(
    primary: AppColors.electricViolet,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFE9E3FF),
    onPrimaryContainer: Color(0xFF28165F),
    secondary: AppColors.digitalCyan,
    onSecondary: Color(0xFF102B31),
    secondaryContainer: Color(0xFFD8F6FB),
    onSecondaryContainer: Color(0xFF163A42),
    tertiary: AppColors.softPink,
    onTertiary: Color(0xFF3B1930),
    tertiaryContainer: Color(0xFFFBE4F4),
    onTertiaryContainer: Color(0xFF48233C),
    error: Color(0xFFE05C70),
    onError: Colors.white,
    errorContainer: Color(0xFFFFE1E5),
    onErrorContainer: Color(0xFF5D1724),
    surface: AppColors.lightSurface,
    onSurface: AppColors.lightTextPrimary,
    onSurfaceVariant: AppColors.lightTextSecondary,
    outline: Color(0xFFBDB8CA),
    outlineVariant: AppColors.lightBorder,
    surfaceContainerLowest: Colors.white,
    surfaceContainerLow: AppColors.lightSurfaceSecondary,
    surfaceContainer: AppColors.lightSurfaceSecondary,
    surfaceContainerHigh: AppColors.lightSurfaceTertiary,
    surfaceContainerHighest: Color(0xFFE2DDEC),
    inverseSurface: AppColors.darkSurface,
    onInverseSurface: AppColors.darkTextPrimary,
    inversePrimary: Color(0xFFB7A6FF),
  );

  static const _darkScheme = ColorScheme.dark(
    primary: Color(0xFFA18BFF),
    onPrimary: Color(0xFF24185E),
    primaryContainer: Color(0xFF44377A),
    onPrimaryContainer: Color(0xFFE5DEFF),
    secondary: Color(0xFF65D8EE),
    onSecondary: Color(0xFF10343C),
    secondaryContainer: Color(0xFF20434B),
    onSecondaryContainer: Color(0xFFD0F5FA),
    tertiary: Color(0xFFE9A4D6),
    onTertiary: Color(0xFF421F37),
    tertiaryContainer: Color(0xFF543249),
    onTertiaryContainer: Color(0xFFFFD8F2),
    error: Color(0xFFF17B8D),
    onError: Color(0xFF4A101B),
    errorContainer: Color(0xFF5E2632),
    onErrorContainer: Color(0xFFFFD9DE),
    surface: AppColors.darkSurface,
    onSurface: AppColors.darkTextPrimary,
    onSurfaceVariant: AppColors.darkTextSecondary,
    outline: Color(0xFF817B94),
    outlineVariant: AppColors.darkBorder,
    surfaceContainerLowest: AppColors.darkBackground,
    surfaceContainerLow: AppColors.darkSurface,
    surfaceContainer: AppColors.darkSurfaceSecondary,
    surfaceContainerHigh: AppColors.darkSurfaceTertiary,
    surfaceContainerHighest: Color(0xFF3A3550),
    inverseSurface: AppColors.lightSurface,
    onInverseSurface: AppColors.lightTextPrimary,
    inversePrimary: AppColors.electricViolet,
  );

  static final ThemeData light = _build(_lightScheme, Brightness.light);
  static final ThemeData dark = _build(_darkScheme, Brightness.dark);

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(16);
    final textTheme = Typography.material2021().black.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
      fontFamily: 'Roboto',
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Roboto',
      colorScheme: scheme,
      scaffoldBackgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightSurface,
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontSize: 36,
          fontWeight: FontWeight.w700,
          letterSpacing: -1.2,
        ),
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontSize: 28,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.7,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(fontSize: 16),
        bodyMedium: textTheme.bodyMedium?.copyWith(fontSize: 14),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      extensions: [
        AppSemanticColors(
          success: isDark ? const Color(0xFF4AC9A0) : const Color(0xFF27AE83),
          warning: isDark ? const Color(0xFFF1B85B) : const Color(0xFFE9A23B),
          info: isDark ? const Color(0xFF69C5EB) : const Color(0xFF48A8D8),
        ),
      ],
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark
            ? AppColors.darkBackground
            : AppColors.lightSurface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w700,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          disabledBackgroundColor: scheme.primary.withValues(alpha: 0.45),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          foregroundColor: scheme.primary,
          side: BorderSide(color: scheme.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: TextStyle(color: scheme.onSurfaceVariant),
        labelStyle: TextStyle(color: scheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: borderRadius,
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: scheme.surface,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.24 : 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelSmall?.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: scheme.primary.withValues(alpha: 0.14),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: textTheme.labelMedium?.copyWith(color: scheme.onSurface),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.onPrimary
              : scheme.outline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : scheme.surfaceContainerHigh,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primary.withValues(alpha: 0.12),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? AppColors.darkSurfaceTertiary
            : scheme.onSurface,
        contentTextStyle: TextStyle(color: scheme.surface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
