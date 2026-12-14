import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/models/taxon.dart';
import 'package:kepoalam_2005/providers/journal_provider.dart';
import 'package:kepoalam_2005/screens/detail_screen.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

void main() {
  final taxon = Taxon(
    id: 1,
    name: 'Pycnonotus aurigaster',
    rank: 'species',
    commonName: 'Kutilang',
    iconicTaxonName: 'Aves',
    observationsCount: 48210,
  );

  /// Membuat halaman detail untuk tes.
  Widget buatHalaman() => ChangeNotifierProvider(
        create: (_) => JournalProvider(
          MemoryJournalStore(),
          FakeAuthService(initialEmail: 'a@b.com'),
        ),
        child: MaterialApp(home: DetailScreen(taxon: taxon)),
      );

  testWidgets('Detail menampilkan data dari constructor', (tester) async {
    await tester.pumpWidget(buatHalaman());

    expect(find.text('Kutilang'), findsOneWidget);
    expect(find.text('Pycnonotus aurigaster'), findsOneWidget);
    expect(find.text('48.210'), findsOneWidget);
    expect(find.text('Baca di Wikipedia'), findsNothing);
  });

  testWidgets('Tombol simpan berubah setelah disimpan', (tester) async {
    await tester.pumpWidget(buatHalaman());
    expect(find.text('Simpan ke jurnal'), findsOneWidget);

    await tester.tap(find.text('Simpan ke jurnal'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Sudah ada di jurnal'), findsOneWidget);
  });
}