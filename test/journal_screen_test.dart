import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/models/taxon.dart';
import 'package:kepoalam_2005/providers/journal_provider.dart';
import 'package:kepoalam_2005/screens/journal_screen.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

final taxon = Taxon(
  id: 1,
  name: 'Pycnonotus aurigaster',
  rank: 'species',
  commonName: 'Kutilang',
  iconicTaxonName: 'Aves',
  observationsCount: 10,
);

Future<void> tunggu(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Membuka JournalScreen; [isi] = apakah jurnal sudah berisi satu spesies.
Future<void> buka(WidgetTester tester, {required bool isi}) async {
  final provider = JournalProvider(
    MemoryJournalStore(),
    FakeAuthService(initialEmail: 'a@b.com'),
  );
  if (isi) await tester.runAsync(() => provider.add(taxon));

  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: provider,
      child: const MaterialApp(home: Scaffold(body: JournalScreen())),
    ),
  );
  await tunggu(tester);
}

void main() {
  testWidgets('Jurnal kosong menampilkan pesan', (tester) async {
    await buka(tester, isi: false);
    expect(find.textContaining('Jurnalmu masih kosong'), findsOneWidget);
  });

  testWidgets('Jurnal berisi menampilkan kartu spesies', (tester) async {
    await buka(tester, isi: true);
    expect(find.text('Kutilang'), findsOneWidget);
    expect(find.text('Belum ada catatan'), findsOneWidget);
  });

  testWidgets('Edit catatan tersimpan dan tampil di kartu', (tester) async {
    await buka(tester, isi: true);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tunggu(tester);
    await tester.tap(find.text('Edit catatan'));
    await tunggu(tester);

    await tester.enterText(find.byType(TextField), 'Di depan kampus');
    await tester.tap(find.widgetWithText(FilledButton, 'Simpan'));
    await tunggu(tester);

    expect(find.text('Di depan kampus'), findsOneWidget);
  });

  testWidgets('Hapus meminta konfirmasi lalu menghapus', (tester) async {
    await buka(tester, isi: true);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tunggu(tester);
    await tester.tap(find.text('Hapus'));
    await tunggu(tester);

    expect(find.text('Hapus dari jurnal?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tunggu(tester);

    expect(find.text('Kutilang'), findsNothing);
    expect(find.textContaining('Jurnalmu masih kosong'), findsOneWidget);
  });

  testWidgets('Geser ke kiri meminta konfirmasi lalu menghapus', (tester) async {
    await buka(tester, isi: true);

    await tester.drag(find.byType(Dismissible), const Offset(-600, 0));
    await tunggu(tester);

    expect(find.text('Hapus dari jurnal?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Hapus'));
    await tunggu(tester);
    await tunggu(tester); // menunggu animasi geser dan menyusut selesai

    expect(find.text('Kutilang'), findsNothing);
    expect(find.textContaining('Jurnalmu masih kosong'), findsOneWidget);
  });
}