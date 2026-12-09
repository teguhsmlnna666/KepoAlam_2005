import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kepoalam_2005/models/taxon.dart';
import 'package:kepoalam_2005/screens/detail_screen.dart';

void main() {
  final taxon = Taxon(
    id: 1,
    name: 'Pycnonotus aurigaster',
    rank: 'species',
    commonName: 'Kutilang',
    iconicTaxonName: 'Aves',
    observationsCount: 48210,
  );

  testWidgets('Detail menampilkan data yang dikirim lewat constructor',
      (tester) async {
    await tester.pumpWidget(MaterialApp(home: DetailScreen(taxon: taxon)));

    expect(find.text('Kutilang'), findsOneWidget);
    expect(find.text('Pycnonotus aurigaster'), findsOneWidget);
    expect(find.text('48.210'), findsOneWidget);
    expect(find.text('Simpan ke jurnal'), findsOneWidget);
    expect(find.text('Baca di Wikipedia'), findsNothing); // tidak ada URL
  });
}