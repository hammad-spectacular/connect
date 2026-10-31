import 'package:flutter/material.dart';

/// Core colour tokens for the Connect interface.
///
/// The palette pairs a warm, paper-like neutral background with a cool
/// indigo/violet brand gradient. Keeping every colour in one place means the
/// whole product stays coherent when a screen is restyled.
class AppColors {
  const AppColors._();

  // Brand
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryDeep = Color(0xFF3730A3);
  static const Color violet = Color(0xFF7C3AED);
  static const Color cyan = Color(0xFF0891B2);

  // Accents
  static const Color success = Color(0xFF059669);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);
  static const Color rose = Color(0xFFE11D48);

  // Light surfaces
  static const Color lightBackground = Color(0xFFF7F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceAlt = Color(0xFFF1EEE8);
  static const Color lightBorder = Color(0xFFE6E2D9);
  static const Color lightBorderStrong = Color(0xFFD6D1C6);
  static const Color textPrimary = Color(0xFF1C1917);
  static const Color textSecondary = Color(0xFF78716C);

  // Dark surfaces
  static const Color darkBackground = Color(0xFF0B0A09);
  static const Color darkSurface = Color(0xFF171513);
  static const Color darkSurfaceAlt = Color(0xFF211E1B);
  static const Color darkBorder = Color(0xFF2C2824);
  static const Color darkBorderStrong = Color(0xFF3B3630);
  static const Color darkTextPrimary = Color(0xFFFAF9F7);
  static const Color darkTextSecondary = Color(0xFFA8A29E);
}

/// Consistent corner radii across cards, fields and buttons.
class AppRadii {
  const AppRadii._();

  static const double sm = 10;
  static const double md = 14;
  static const double lg = 18;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius field = BorderRadius.all(Radius.circular(md));
  static const BorderRadius sheet = BorderRadius.all(Radius.circular(xl));
}

/// Spacing scale used by layouts.
class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double huge = 48;
}

/// Signature gradients and per-department accent colours.
class AppGradients {
  const AppGradients._();

  static const LinearGradient brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6366F1), Color(0xFF7C3AED)],
  );

  static const LinearGradient brandDeep = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4338CA), Color(0xFF6D28D9)],
  );

  static const LinearGradient sunset = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF59E0B), Color(0xFFE11D48)],
  );

  static const LinearGradient mint = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10B981), Color(0xFF0E7490)],
  );

  static const LinearGradient hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF312E81), Color(0xFF4F46E5), Color(0xFF7C3AED)],
  );

  static const List<LinearGradient> memberAvatars = [
    LinearGradient(colors: [Color(0xFF6366F1), Color(0xFF4338CA)]),
    LinearGradient(colors: [Color(0xFFA855F7), Color(0xFF7C3AED)]),
    LinearGradient(colors: [Color(0xFF10B981), Color(0xFF047857)]),
    LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFB45309)]),
    LinearGradient(colors: [Color(0xFFF43F5E), Color(0xFFBE123C)]),
    LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF0E7490)]),
    LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF5B21B6)]),
    LinearGradient(colors: [Color(0xFFEC4899), Color(0xFF9D174D)]),
  ];

  /// Accent used to tint department badges and avatars.
  static Color forDepartment(String department) {
    switch (department) {
      case 'Software Engineering':
        return AppColors.primary;
      case 'Computer Science':
        return AppColors.violet;
      case 'Electrical Engineering':
        return AppColors.warning;
      case 'Business Administration':
        return AppColors.rose;
      case 'Data Science':
        return AppColors.success;
      case 'Cybersecurity':
        return AppColors.danger;
      default:
        return AppColors.cyan;
    }
  }

  static LinearGradient memberAvatar(String name) {
    if (name.isEmpty) return memberAvatars.first;
    final hash = name.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
    return memberAvatars[hash % memberAvatars.length];
  }
}

/// Soft elevation used instead of hard Material shadows.
class AppShadows {
  const AppShadows._();

  static List<BoxShadow> soft(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.05),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ];
  }

  static List<BoxShadow> glow(Color color) => [
        BoxShadow(
          color: color.withValues(alpha: 0.28),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ];
}

/// Theme-aware shortcuts so widgets do not repeat brightness checks.
extension AppThemeContext on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  ColorScheme get scheme => Theme.of(this).colorScheme;

  Color get cardColor => Theme.of(this).cardColor;

  Color get pageColor => Theme.of(this).scaffoldBackgroundColor;

  Color get borderColor =>
      isDark ? AppColors.darkBorder : AppColors.lightBorder;

  Color get strongBorderColor =>
      isDark ? AppColors.darkBorderStrong : AppColors.lightBorderStrong;

  Color get subtleFill =>
      isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt;

  Color get mutedText =>
      isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;

  Color get titleColor =>
      isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;

  Color get brandColor =>
      isDark ? const Color(0xFF818CF8) : AppColors.primary;
}

/// Builds the light and dark themes from the shared tokens above.
class AppTheme {
  const AppTheme._();

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final background =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final surfaceAlt =
        isDark ? AppColors.darkSurfaceAlt : AppColors.lightSurfaceAlt;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textPrimary =
        isDark ? AppColors.darkTextPrimary : AppColors.textPrimary;
    final textSecondary =
        isDark ? AppColors.darkTextSecondary : AppColors.textSecondary;
    final primary = isDark ? const Color(0xFF818CF8) : AppColors.primary;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: isDark ? const Color(0xFF15122B) : Colors.white,
      primaryContainer: isDark
          ? const Color(0xFF262250)
          : const Color(0xFFE7E4FF),
      onPrimaryContainer:
          isDark ? const Color(0xFFD9D6FF) : AppColors.primaryDeep,
      secondary: isDark ? const Color(0xFFC4B5FD) : AppColors.violet,
      onSecondary: isDark ? const Color(0xFF1B1230) : Colors.white,
      secondaryContainer: isDark
          ? const Color(0xFF2D2350)
          : const Color(0xFFF1EAFE),
      onSecondaryContainer:
          isDark ? const Color(0xFFE9DEFF) : const Color(0xFF4C1D95),
      tertiary: isDark ? const Color(0xFF67E8F9) : AppColors.cyan,
      onTertiary: isDark ? const Color(0xFF0B2A30) : Colors.white,
      error: isDark ? const Color(0xFFFCA5A5) : AppColors.danger,
      onError: Colors.white,
      surface: surface,
      onSurface: textPrimary,
      surfaceContainerHighest: surfaceAlt,
      onSurfaceVariant: textSecondary,
      outline: border,
      outlineVariant: border,
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: textPrimary,
      onInverseSurface: surface,
      inversePrimary: isDark ? AppColors.primary : const Color(0xFFA5B4FC),
    );

    final baseTextTheme = ThemeData(brightness: brightness).textTheme;
    final textTheme = baseTextTheme
        .apply(bodyColor: textPrimary, displayColor: textPrimary)
        .copyWith(
          displaySmall: baseTextTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
            color: textPrimary,
          ),
          headlineMedium: baseTextTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.9,
            color: textPrimary,
          ),
          headlineSmall: baseTextTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: textPrimary,
          ),
          titleLarge: baseTextTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
            color: textPrimary,
          ),
          titleMedium: baseTextTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
            color: textPrimary,
          ),
          titleSmall: baseTextTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          bodyLarge: baseTextTheme.bodyLarge?.copyWith(
            height: 1.45,
            fontSize: 15,
            color: textPrimary,
          ),
          bodyMedium: baseTextTheme.bodyMedium?.copyWith(
            height: 1.45,
            fontSize: 14,
            color: textPrimary,
          ),
          bodySmall: baseTextTheme.bodySmall?.copyWith(
            fontSize: 12.5,
            height: 1.4,
            color: textSecondary,
          ),
          labelLarge: baseTextTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          labelMedium: baseTextTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: textSecondary,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      cardColor: surface,
      dividerColor: border,
      fontFamily: null,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        titleTextStyle: textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(color: border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.darkBackground : AppColors.lightSurface,
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
        labelStyle: TextStyle(color: textSecondary, fontSize: 13.5),
        floatingLabelStyle: TextStyle(
          color: primary,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
        hintStyle: TextStyle(color: textSecondary.withValues(alpha: 0.75)),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        border: OutlineInputBorder(
          borderRadius: AppRadii.field,
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.field,
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.field,
          borderSide: BorderSide(color: primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.field,
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.field,
          borderSide: const BorderSide(color: AppColors.danger, width: 1.6),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: primary,
          foregroundColor: isDark ? const Color(0xFF15122B) : Colors.white,
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: textSecondary,
          highlightColor: primary.withValues(alpha: 0.08),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? surface : Colors.white,
        selectedColor: primary,
        disabledColor: surfaceAlt,
        side: BorderSide(color: border),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: textSecondary,
        ),
        secondaryLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: isDark ? const Color(0xFF15122B) : Colors.white,
        ),
        brightness: brightness,
        showCheckmark: false,
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.sheet,
          side: BorderSide(color: border),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: textSecondary),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor:
            isDark ? AppColors.darkSurfaceAlt : AppColors.textPrimary,
        contentTextStyle: TextStyle(
          color: isDark ? AppColors.darkTextPrimary : Colors.white,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        elevation: 0,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceAlt : AppColors.textPrimary,
          borderRadius: BorderRadius.circular(AppRadii.sm),
        ),
        textStyle: const TextStyle(color: Colors.white, fontSize: 12),
        waitDuration: const Duration(milliseconds: 450),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        linearMinHeight: 6,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primary,
        selectionColor: primary.withValues(alpha: 0.22),
        selectionHandleColor: primary,
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(surface),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md),
              side: BorderSide(color: border),
            ),
          ),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: textSecondary,
        textColor: textPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    );
  }
}
