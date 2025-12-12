import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/local_storage.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _isLoading = false;

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get isLoading => _isLoading;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLightMode => _themeMode == ThemeMode.light;
  bool get isSystemMode => _themeMode == ThemeMode.system;

  // Initialize theme
  Future<void> initializeTheme() async {
    _setLoading(true);
    try {
      final savedTheme = localStorage.getThemeMode();
      if (savedTheme != null) {
        _themeMode = _parseThemeMode(savedTheme);
      } else {
        _themeMode = ThemeMode.system;
      }
      notifyListeners();
    } catch (e) {
      print('Error initializing theme: $e');
      _themeMode = ThemeMode.system;
    } finally {
      _setLoading(false);
    }
  }

  // Set theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      _themeMode = mode;
      await localStorage.saveThemeMode(mode.toString());
      notifyListeners();
    } catch (e) {
      print('Error setting theme mode: $e');
    }
  }

  // Toggle between light and dark
  Future<void> toggleTheme() async {
    try {
      if (_themeMode == ThemeMode.light) {
        await setThemeMode(ThemeMode.dark);
      } else if (_themeMode == ThemeMode.dark) {
        await setThemeMode(ThemeMode.light);
      } else {
        // If system mode, toggle based on current system brightness
        await setThemeMode(ThemeMode.light);
      }
    } catch (e) {
      print('Error toggling theme: $e');
    }
  }

  // Set to system mode
  Future<void> setSystemTheme() async {
    await setThemeMode(ThemeMode.system);
  }

  // Set to light mode
  Future<void> setLightTheme() async {
    await setThemeMode(ThemeMode.light);
  }

  // Set to dark mode
  Future<void> setDarkTheme() async {
    await setThemeMode(ThemeMode.dark);
  }

  // Get theme mode string for display
  String getThemeModeString() {
    switch (_themeMode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  // Get theme mode icon
  IconData getThemeModeIcon() {
    switch (_themeMode) {
      case ThemeMode.light:
        return Icons.light_mode;
      case ThemeMode.dark:
        return Icons.dark_mode;
      case ThemeMode.system:
        return Icons.brightness_auto;
    }
  }

  // Check if theme is dark based on context
  bool isDark(BuildContext context) {
    if (_themeMode == ThemeMode.system) {
      return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
    return _themeMode == ThemeMode.dark;
  }

  // Get current theme data
  ThemeData getCurrentTheme(BuildContext context) {
    if (isDark(context)) {
      return ThemeData.dark();
    } else {
      return ThemeData.light();
    }
  }

  // Private helper methods
  ThemeMode _parseThemeMode(String modeString) {
    switch (modeString) {
      case 'ThemeMode.light':
        return ThemeMode.light;
      case 'ThemeMode.dark':
        return ThemeMode.dark;
      case 'ThemeMode.system':
        return ThemeMode.system;
      default:
        return ThemeMode.system;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  // Static method to access provider
  static ThemeProvider of(BuildContext context) {
    return Provider.of<ThemeProvider>(context, listen: false);
  }
}
