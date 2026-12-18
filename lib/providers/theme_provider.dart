import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends Notifier<Color> {
  static const _key = 'theme_primary_color';

  @override
  Color build() {
    _load();
    return Colors.teal; // Default color
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final colorVal = prefs.getInt(_key);
    if (colorVal != null) {
      state = Color(colorVal);
    }
  }

  Future<void> setThemeColor(Color color) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, color.toARGB32());
    state = color;
  }
}

final themeProvider = NotifierProvider<ThemeNotifier, Color>(
  ThemeNotifier.new,
);
