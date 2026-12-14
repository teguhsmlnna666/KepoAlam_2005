import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/main.dart';
import 'package:kepoalam_2005/services/auth_service.dart';

import 'fakes.dart';

/// Membuka aplikasi untuk tes.
Future<void> bukaAplikasi(WidgetTester tester) async {
  await tester.pumpWidget(
    KepoAlamApp(
      authService: FakeAuthService(),
      journalStore: MemoryJournalStore(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

/// Mengisi form lalu menekan Masuk.
Future<void> isiDanTekanMasuk(
  WidgetTester tester,
  String email,
  String password,
) async {
  await tester.enterText(find.byType(TextFormField).at(0), email);
  await tester.enterText(find.byType(TextFormField).at(1), password);
  await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

void main() {
  testWidgets('Belum login -> tampil halaman Masuk', (tester) async {
    await bukaAplikasi(tester);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Form kosong menampilkan pesan validasi', (tester) async {
    await bukaAplikasi(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
  });

  testWidgets('Password salah -> pesan error', (tester) async {
    await bukaAplikasi(tester);
    await isiDanTekanMasuk(tester, 'a@b.com', 'salah');
    expect(find.text('Email atau password salah.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('Login benar -> masuk ke aplikasi', (tester) async {
    await bukaAplikasi(tester);
    await isiDanTekanMasuk(tester, 'a@b.com', 'benar123');
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  test('kode error Firebase diterjemahkan ke bahasa Indonesia', () {
    expect(authMessageFor('invalid-credential'), 'Email atau password salah.');
    expect(authMessageFor('email-already-in-use'), 'Email sudah terdaftar.');
    expect(authMessageFor('kode-aneh'), contains('kode-aneh'));
  });
}