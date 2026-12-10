import 'package:material_ui/material_ui.dart';

class AppTheme {
  AppTheme._();

  static const Color fondoPrincipal = Color(0xFF101813);
  static const Color tarjeta = Color(0xFF1B2820);
  static const Color verdePrincipal = Color(0xFF39D98A);
  static const Color verdeSecundario = Color(0xFF237A50);
  static const Color textoPrincipal = Color(0xFFFFFFFF);
  static const Color textoSecundario = Color(0xFFA7B5AA);
  static const Color divisor = Color(0xFF304037);
  static const Color error = Color(0xFFFF6464);

  static ThemeData get dark {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: verdePrincipal,
          brightness: Brightness.dark,
        ).copyWith(
          primary: verdePrincipal,
          secondary: verdeSecundario,
          surface: tarjeta,
          onSurface: textoPrincipal,
          error: error,
          outlineVariant: divisor,
        );

    final textTheme = const TextTheme(
      headlineLarge: TextStyle(
        color: textoPrincipal,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: TextStyle(
        color: textoPrincipal,
        fontWeight: FontWeight.bold,
      ),
      headlineSmall: TextStyle(
        color: textoPrincipal,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: TextStyle(color: textoPrincipal, fontWeight: FontWeight.bold),
      titleMedium: TextStyle(
        color: textoPrincipal,
        fontWeight: FontWeight.bold,
      ),
      titleSmall: TextStyle(color: textoPrincipal, fontWeight: FontWeight.bold),
      bodyLarge: TextStyle(color: textoPrincipal),
      bodyMedium: TextStyle(color: textoPrincipal),
      bodySmall: TextStyle(color: textoSecundario),
      labelLarge: TextStyle(color: textoPrincipal, fontWeight: FontWeight.bold),
      labelMedium: TextStyle(color: textoSecundario),
      labelSmall: TextStyle(color: textoSecundario),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: fondoPrincipal,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: fondoPrincipal,
        elevation: 0,
        foregroundColor: textoPrincipal,
        iconTheme: IconThemeData(color: textoPrincipal),
        actionsIconTheme: IconThemeData(color: textoPrincipal),
        titleTextStyle: TextStyle(
          color: textoPrincipal,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      cardTheme: const CardThemeData(
        color: tarjeta,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: verdePrincipal,
          foregroundColor: fondoPrincipal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: verdePrincipal),
      ),
      iconTheme: const IconThemeData(color: textoPrincipal),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: verdePrincipal,
      ),
      dividerTheme: const DividerThemeData(color: divisor),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: tarjeta,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        todayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? fondoPrincipal
              : verdePrincipal,
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? fondoPrincipal
              : textoPrincipal,
        ),
        dayOverlayColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? verdePrincipal : null,
        ),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? verdePrincipal : null,
        ),
        headerForegroundColor: textoPrincipal,
        yearForegroundColor: WidgetStateProperty.resolveWith(
          (states) => textoPrincipal,
        ),
        rangePickerBackgroundColor: tarjeta,
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: verdePrincipal,
        ),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: verdePrincipal,
        ),
      ),
    );
  }
}
