import 'package:flutter/material.dart';

/// Paleta coral / rosa del diseño.
abstract final class AppColors {
  static const coral = Color(0xFFEE7C70);
  static const coralOscuro = Color(0xFFD9605A);
  static const coralSuave = Color(0xFFF4A39A);
  static const rosa = Color(0xFFFCE4E1);
  static const rosaMedio = Color(0xFFF8D2CD);
  static const texto = Color(0xFF2F2626);
  static const textoSuave = Color(0xFF8C7F7E);
  static const fueraDeMes = Color(0xFFC4B8B7);

  static const fondo = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFDEDEB), Color(0xFFF9D7D3)],
  );

  static List<BoxShadow> sombra([double opacidad = 0.12]) => [
    BoxShadow(
      color: coral.withValues(alpha: opacidad),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}

ThemeData construirTema() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: AppColors.coral,
        brightness: Brightness.light,
      ).copyWith(
        primary: AppColors.coral,
        onPrimary: Colors.white,
        primaryContainer: AppColors.rosaMedio,
        onPrimaryContainer: AppColors.texto,
        secondaryContainer: AppColors.rosaMedio,
        onSecondaryContainer: AppColors.texto,
        surface: Colors.white,
        onSurface: AppColors.texto,
        error: AppColors.coralOscuro,
      );

  final radio14 = BorderRadius.circular(14);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.rosa,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.rosa,
      prefixIconColor: AppColors.coral,
      border: OutlineInputBorder(
        borderRadius: radio14,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: radio14,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: radio14,
        borderSide: const BorderSide(color: AppColors.coral, width: 1.5),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      dragHandleColor: AppColors.rosaMedio,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.coral,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.texto,
        iconColor: AppColors.coral,
        minimumSize: const Size(0, 48),
        side: const BorderSide(color: AppColors.rosaMedio, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: radio14),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        backgroundColor: AppColors.rosa,
        foregroundColor: AppColors.coralOscuro,
        selectedBackgroundColor: AppColors.coral,
        selectedForegroundColor: Colors.white,
        side: const BorderSide(color: AppColors.rosaMedio),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.coral,
      foregroundColor: Colors.white,
      shape: StadiumBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.texto,
      shape: RoundedRectangleBorder(borderRadius: radio14),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    datePickerTheme: const DatePickerThemeData(
      backgroundColor: Colors.white,
      headerBackgroundColor: AppColors.coral,
      headerForegroundColor: Colors.white,
    ),
    timePickerTheme: TimePickerThemeData(
      backgroundColor: Colors.white,
      dayPeriodBorderSide: const BorderSide(color: AppColors.coralSuave),
      dayPeriodColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? AppColors.coral
            : Colors.transparent,
      ),
      dayPeriodTextColor: WidgetStateColor.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? Colors.white
            : AppColors.coralOscuro,
      ),
    ),
  );
}
