import 'package:flutter/material.dart';
import '../services/local_storage.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  bool get isDarkMode => _isDarkMode;

  Future<void> loadTheme() async {
    _isDarkMode = await LocalStorage.getDarkMode();
    notifyListeners();
  }

  Future<void> toggleTheme(bool value) async {
    _isDarkMode = value;

    await LocalStorage.saveDarkMode(value);

    notifyListeners();
  }

  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      scaffoldBackgroundColor: const Color(0xFFFEF7FF),

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF7A7F22),
        brightness: Brightness.light,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF29252D),
        elevation: 0,
      ),

      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xFFF3EDF7),
        indicatorColor: Color(0xFFD9D7A3),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFE6E0E9),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,

      scaffoldBackgroundColor: const Color(0xFF1C1B1F),

      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF7A7F22),
        brightness: Brightness.dark,
      ),

      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF25232A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xFF25232A),
        indicatorColor: Color(0xFF57582A),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF302D35),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(22),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
