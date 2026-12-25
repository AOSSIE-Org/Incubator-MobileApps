import 'package:flutter/material.dart';

/// The colors of `brand/Brand.md`.
const brandTeal = Color(0xFF0B6E6E);
const brandDeepTeal = Color(0xFF074C4C);
const brandAmber = Color(0xFFF2A541);

/// Text and icons on amber.
const onAmber = Color(0xFF2B1B00);

const cardRadius = BorderRadius.all(Radius.circular(20));

ThemeData appTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final colors = ColorScheme.fromSeed(
    seedColor: brandTeal,
    primary: light ? brandTeal : null,
    primaryContainer: light ? const Color(0xFFCFE6E4) : null,
    onPrimaryContainer: light ? brandDeepTeal : null,
    secondaryContainer: light ? const Color(0xFFCFE6E4) : null,
    brightness: brightness,
  );
  final base = ThemeData(colorScheme: colors);
  final text = base.textTheme;
  return base.copyWith(
    scaffoldBackgroundColor: colors.surfaceContainerLow,
    textTheme: text.copyWith(
      displaySmall: text.displaySmall!.copyWith(fontWeight: FontWeight.w700),
      headlineMedium: text.headlineMedium!.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleLarge: text.titleLarge!.copyWith(fontWeight: FontWeight.w700),
      titleMedium: text.titleMedium!.copyWith(fontWeight: FontWeight.w600),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surfaceContainerLow,
      titleTextStyle: text.titleLarge!.copyWith(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: colors.onSurface,
      ),
    ),
    cardTheme: CardThemeData(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: light ? colors.surfaceContainerLowest : colors.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: cardRadius,
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.5)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        textStyle: text.titleMedium!.copyWith(fontWeight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: brandAmber,
      foregroundColor: onAmber,
      extendedTextStyle: text.titleMedium!.copyWith(
        fontWeight: FontWeight.w700,
      ),
      extendedPadding: const EdgeInsets.symmetric(horizontal: 28),
      shape: const StadiumBorder(),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: light
          ? colors.surfaceContainerLowest
          : colors.surfaceContainer,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(16)),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
  );
}
