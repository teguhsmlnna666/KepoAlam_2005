import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/providers/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Tanpa pilihan tersimpan, mengikuti sistem', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ThemeProvider();
    await provider.load();
    expect(provider.mode, ThemeMode.system);
  });

  test('Memuat pilihan gelap yang tersimpan', () async {
    SharedPreferences.setMockInitialValues({ThemeProvider.keyDarkMode: true});
    final provider = ThemeProvider();
    await provider.load();
    expect(provider.mode, ThemeMode.dark);
  });

  test('setDark mengubah mode dan menyimpannya', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ThemeProvider();
    await provider.setDark(true);
    expect(provider.mode, ThemeMode.dark);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(ThemeProvider.keyDarkMode), isTrue);

    await provider.setDark(false);
    expect(provider.mode, ThemeMode.light);
    expect(prefs.getBool(ThemeProvider.keyDarkMode), isFalse);
  });
}