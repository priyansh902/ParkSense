import 'package:flutter/material.dart';

import 'parksense_colors.dart';
import 'parksense_spacing.dart';

class ParkSenseTheme {
  ParkSenseTheme._();

  static ThemeData get darkTheme {
    const colorScheme = ColorScheme.dark(
      brightness: Brightness.dark,
      primary: ParkSenseColors.primary,
      onPrimary: ParkSenseColors.background,
      secondary: ParkSenseColors.secondary,
      onSecondary: ParkSenseColors.background,
      surface: ParkSenseColors.surface,
      onSurface: ParkSenseColors.primaryText,
      surfaceContainerHighest: ParkSenseColors.elevatedSurface,
      onSurfaceVariant: ParkSenseColors.secondaryText,
      outline: ParkSenseColors.border,
      error: ParkSenseColors.danger,
      onError: ParkSenseColors.primaryText,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ParkSenseColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: ParkSenseColors.background,
        foregroundColor: ParkSenseColors.primaryText,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: ParkSenseColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ParkSenseSpacing.cardRadius),
          side: const BorderSide(color: ParkSenseColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: ParkSenseColors.border,
        thickness: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ParkSenseColors.primary,
          foregroundColor: ParkSenseColors.background,
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ParkSenseColors.primaryText,
          side: const BorderSide(color: ParkSenseColors.border),
          minimumSize: const Size(48, 46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ParkSenseColors.primaryText;
          }
          return ParkSenseColors.secondaryText;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return ParkSenseColors.safe;
          }
          return ParkSenseColors.elevatedSurface;
        }),
      ),
    );
  }
}
