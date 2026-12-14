import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/providers/journal_provider.dart';
import 'package:kepoalam_2005/providers/theme_provider.dart';
import 'package:kepoalam_2005/screens/settings_screen.dart';
import 'package:kepoalam_2005/services/auth_service.dart';
import 'package:kepoalam_2005/theme/app_theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// Membuka halaman Pengaturan untuk tes.
Future<ThemeProvider> buka(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final theme = ThemeProvider();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<AuthService>.value(
          value: FakeAuthService(initialEmail: 'a@b.com'),
        ),
        ChangeNotifierProvider.value(value: theme),
        ChangeNotifierProvider(
          create: (context) => JournalProvider(
            MemoryJournalStore(),
            context.read<AuthService>(),
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, t, child) => MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: t.mode,
          home: const Scaffold(body: SettingsScreen()),
        ),
      ),
    ),
  );
  await tester.pump();
  return theme;
}

void main() {
  testWidgets('Menampilkan email dan jumlah temuan', (tester) async {
    await buka(tester);
    expect(find.text('a@b.com'), findsOneWidget);
    expect(find.text('Temuan di jurnal'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('Saklar mode gelap mengubah tema', (tester) async {
    final theme = await buka(tester);
    expect(theme.mode, ThemeMode.system);

    await tester.tap(find.byType(Switch));
    await tester.pump(const Duration(milliseconds: 400));

    expect(theme.mode, ThemeMode.dark);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });
}