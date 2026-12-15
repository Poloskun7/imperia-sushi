import 'package:material_ui/material_ui.dart';

const nightBarInputSurface = Color(0xFF121310);
const nightBarStepperSurface = Color(0xFF30312B);

ThemeData buildNightBarTheme() {
  const colors = ColorScheme.dark(
    primary: Color(0xFFFFB58C),
    onPrimary: Color(0xFF2B1B12),
    primaryContainer: Color(0xFF4C3529),
    onPrimaryContainer: Color(0xFFFCF4E5),
    secondary: Color(0xFFBBB9A9),
    onSecondary: Color(0xFF171815),
    secondaryContainer: Color(0xFFFCF4E5),
    onSecondaryContainer: Color(0xFF171815),
    tertiary: Color(0xFFFFB58C),
    onTertiary: Color(0xFF2B1B12),
    tertiaryContainer: Color(0xFF4C3529),
    onTertiaryContainer: Color(0xFFFCF4E5),
    surface: Color(0xFF151613),
    onSurface: Color(0xFFFCF4E5),
    onSurfaceVariant: Color(0xFFBBB9A9),
    surfaceContainer: Color(0xFF1D1E1A),
    outline: Color(0xFF54554C),
    outlineVariant: Color(0xFF35362F),
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    fontFamily: 'Manrope',
    fontFamilyFallback: const ['Noto Sans Armenian'],
  );

  final inputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(9),
    borderSide: BorderSide(color: colors.outline),
  );

  return base.copyWith(
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: colors.surface,
      selectedColor: colors.secondaryContainer,
      shape: const StadiumBorder(),
      showCheckmark: false,
      side: BorderSide(color: colors.outlineVariant),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      labelStyle: base.textTheme.labelLarge!.copyWith(
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onSecondaryContainer
              : colors.onSurface,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: nightBarInputSurface,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),
      errorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.error),
      ),
      focusedErrorBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colors.error, width: 2),
      ),
      contentPadding: const EdgeInsets.all(12),
    ),
    textTheme: base.textTheme.copyWith(
      displaySmall: base.textTheme.displaySmall!.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w800,
        fontFamilyFallback: const ['Noto Sans Armenian'],
        color: colors.onSurface,
      ),
      headlineMedium: base.textTheme.headlineMedium!.copyWith(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w800,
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
      backgroundColor: nightBarInputSurface,
      height: 56,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          size: 21,
          color: states.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
    ),
  );
}
