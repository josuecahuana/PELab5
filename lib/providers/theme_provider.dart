import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class ThemeProvider extends ChangeNotifier {
  final Box _settingsBox = Hive.box('settings');

  bool _isDarkMode = false;
  bool _isAccessibleMode = false;

  bool get isDarkMode => _isDarkMode;
  bool get isAccessibleMode => _isAccessibleMode;

  ThemeProvider() {
    _loadSettings();
  }

  /// Cargar preferencias guardadas
  void _loadSettings() {
    _isDarkMode = _settingsBox.get('darkMode', defaultValue: false);
    _isAccessibleMode = _settingsBox.get('accessibleMode', defaultValue: false);
  }

  /// Cambiar modo oscuro
  void toggleDarkMode() {
    _isDarkMode = !_isDarkMode;
    _settingsBox.put('darkMode', _isDarkMode);
    notifyListeners();
  }

  /// Cambiar modo accesible (fuentes más grandes, botones amplios)
  void toggleAccessibleMode() {
    _isAccessibleMode = !_isAccessibleMode;
    _settingsBox.put('accessibleMode', _isAccessibleMode);
    notifyListeners();
  }

  /// Generar ThemeData completo según configuraciones
  ThemeData getTheme() {
    final baseTheme = _isDarkMode ? ThemeData.dark() : ThemeData.light();

    /// --- TextTheme 100% definido para evitar errores ---
    final fixedTextTheme = const TextTheme(
      displayLarge: TextStyle(fontSize: 32),
      displayMedium: TextStyle(fontSize: 28),
      displaySmall: TextStyle(fontSize: 26),
      headlineLarge: TextStyle(fontSize: 26),
      headlineMedium: TextStyle(fontSize: 24),
      headlineSmall: TextStyle(fontSize: 22),
      titleLarge: TextStyle(fontSize: 22),
      titleMedium: TextStyle(fontSize: 20),
      titleSmall: TextStyle(fontSize: 18),
      bodyLarge: TextStyle(fontSize: 18),
      bodyMedium: TextStyle(fontSize: 16),
      bodySmall: TextStyle(fontSize: 14),
      labelLarge: TextStyle(fontSize: 16),
      labelMedium: TextStyle(fontSize: 14),
      labelSmall: TextStyle(fontSize: 12),
    );

    return baseTheme.copyWith(
      useMaterial3: true,
      colorScheme: baseTheme.colorScheme.copyWith(
        primary: Colors.blue,
        secondary: Colors.green,
      ),

      /// Modo accesible (fuentes más grandes)
      textTheme: _isAccessibleMode
          ? fixedTextTheme.apply(fontSizeFactor: 1.25)
          : fixedTextTheme,

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: _isAccessibleMode
              ? const EdgeInsets.symmetric(vertical: 20, horizontal: 24)
              : const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          textStyle: TextStyle(
            fontSize: _isAccessibleMode ? 20 : 16,
            fontWeight: FontWeight.bold,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: _isAccessibleMode
              ? const EdgeInsets.symmetric(vertical: 20, horizontal: 24)
              : const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          textStyle: TextStyle(
            fontSize: _isAccessibleMode ? 18 : 14,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: _isAccessibleMode
            ? const EdgeInsets.symmetric(vertical: 20, horizontal: 20)
            : const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
        labelStyle: TextStyle(
          fontSize: _isAccessibleMode ? 18 : 14,
        ),
      ),
    );
  }
}
