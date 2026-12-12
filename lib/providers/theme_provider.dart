import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  /// Kunci shared_preferences (dicatat di laporan).
  static const keyDarkMode = 'dark_mode';

  ThemeMode _mode = ThemeMode.system;
  bool _disposed = false;

  ThemeMode get mode => _mode;

  /// Membaca pilihan tersimpan. Jika belum pernah dipilih, ikut sistem.
  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getBool(keyDarkMode);
      if (saved != null) {
        _mode = saved ? ThemeMode.dark : ThemeMode.light;
        _notify();
      }
    } catch (_) {
      // Gagal membaca: tetap ikut sistem.
    }
  }

  Future<void> setDark(bool value) async {
    _mode = value ? ThemeMode.dark : ThemeMode.light;
    _notify(); // tampilan berubah dulu, penyimpanan menyusul
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keyDarkMode, value);
    } catch (_) {}
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}