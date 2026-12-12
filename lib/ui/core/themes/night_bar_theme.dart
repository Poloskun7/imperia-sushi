import 'package:flutter/material.dart';

ThemeData buildNightBarTheme() {
  const colors = ColorScheme.dark(
    primary: Color(0xFFFFB58C),
    onPrimary: Color(0xFF2B1B12),
    surface: Color(0xFF151613),
    onSurface: Color(0xFFFCF4E5),
    onSurfaceVariant: Color(0xFFBBB9A9),
    surfaceContainer: Color(0xFF1D1E1A),
    outlineVariant: Color(0xFF35362F),
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: 'PT Sans',
    fontFamilyFallback: const ['Noto Sans Armenian'],
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall!.copyWith(
        fontFamily: 'PT Serif',
        fontFamilyFallback: const ['Noto Sans Armenian'],
        color: colors.onSurface,
      ),
      headlineMedium: base.textTheme.headlineMedium!.copyWith(
        fontFamily: 'PT Serif',
        fontFamilyFallback: const ['Noto Sans Armenian'],
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.primary,
        side: BorderSide(color: colors.outlineVariant),
        minimumSize: const Size(48, 48),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF121310),
      indicatorColor: colors.surfaceContainer,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}
