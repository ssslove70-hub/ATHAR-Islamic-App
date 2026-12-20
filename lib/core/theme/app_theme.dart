import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_tokens.dart';
import 'app_typography.dart';

/// ثيم Material 3 بالوضعين النهاري والليلي.
abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.emerald,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFD5ECE6),
      onPrimaryContainer: AppColors.emeraldDeep,
      secondary: AppColors.navy,
      onSecondary: Colors.white,
      tertiary: AppColors.matteGold,
      onTertiary: AppColors.navy,
      tertiaryContainer: const Color(0xFFF1E7D3),
      onTertiaryContainer: AppColors.goldText,
      surface: AppColors.ivory,
      onSurface: AppColors.navy,
      onSurfaceVariant: AppColors.calmGrayText,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFFDFBF6),
      surfaceContainer: const Color(0xFFF6F2E8),
      surfaceContainerHigh: const Color(0xFFF0EBDF),
      surfaceContainerHighest: const Color(0xFFEAE4D6),
      outline: AppColors.calmGray,
      outlineVariant: const Color(0xFFE2DCCD),
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.emeraldLight,
      onPrimary: AppColors.navyDeep,
      primaryContainer: const Color(0xFF12463F),
      onPrimaryContainer: const Color(0xFFBFE8DE),
      secondary: AppColors.matteGold,
      onSecondary: AppColors.navy,
      tertiary: AppColors.matteGold,
      onTertiary: AppColors.navy,
      tertiaryContainer: const Color(0xFF3A3222),
      onTertiaryContainer: const Color(0xFFE9D7AF),
      surface: AppColors.navy,
      onSurface: AppColors.ivory,
      onSurfaceVariant: const Color(0xFFB9BEC8),
      surfaceContainerLowest: AppColors.navyDeep,
      surfaceContainerLow: const Color(0xFF182647),
      surfaceContainer: AppColors.navySurface,
      surfaceContainerHigh: const Color(0xFF223355),
      surfaceContainerHighest: const Color(0xFF283B60),
      outline: AppColors.calmGray,
      outlineVariant: const Color(0xFF2E4066),
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) {
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final text = AtharFonts.textTheme(base.textTheme, scheme.onSurface);
    final isLight = scheme.brightness == Brightness.light;
    return base.copyWith(
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isLight ? scheme.surfaceContainerLowest : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: AtharRadius.card,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 0,
        backgroundColor:
            isLight ? scheme.surfaceContainerLowest : scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            color: s.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            // بلا تباعد أحرف: خمس تسميات في 360dp يجب أن تبقى سطرًا واحدًا.
            letterSpacing: 0,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor:
            isLight ? scheme.surfaceContainerLowest : scheme.surfaceContainerLow,
        indicatorColor: scheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: scheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: scheme.onSurfaceVariant),
        selectedLabelTextStyle:
            text.labelMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
        unselectedLabelTextStyle:
            text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chipTheme: ChipThemeData(
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtharRadius.pill)),
        labelStyle: text.labelMedium,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AtharSizes.minTouch, AtharSizes.minTouch),
          padding: const EdgeInsets.symmetric(horizontal: AtharSpacing.xl),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtharRadius.md)),
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isLight ? scheme.surfaceContainerLowest : scheme.surfaceContainer,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AtharRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AtharRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AtharRadius.md),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: scheme.primary,
        minVerticalPadding: AtharSpacing.md,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AtharRadius.md)),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          selectedBackgroundColor: scheme.primaryContainer,
          selectedForegroundColor: scheme.onPrimaryContainer,
          minimumSize: const Size(AtharSizes.minTouch, AtharSizes.minTouch),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
    );
  }
}
