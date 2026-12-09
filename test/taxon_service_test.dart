import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kepoalam_2005/services/taxon_service.dart';

void main() {
  final dua = {
    'results': [
      {
        'id': 1,
        'name': 'Pycnonotus aurigaster',
        'rank': 'species',
        'preferred_common_name': 'Kutilang',
        'observations_count': 10,
      },
      {
        'id': 2,
        'name': 'Passer domesticus',
        'rank': 'species',
        'observations_count': 5,
      },
    ],
  };

  test('hanya mengembalikan data yang punya nama Indonesia', () async {
    final service = TaxonService(
      client: MockClient((req) async {
        expect(req.url.queryParameters['locale'], 'id');
        expect(req.url.queryParameters['q'], 'burung');
        return http.Response(jsonEncode(dua), 200);
      }),
    );
    final hasil = await service.fetchTaxa(query: 'burung');
    expect(hasil.items.length, 1);
    expect(hasil.items.first.displayName, 'Kutilang');
  });

  test('hasil kosong menghasilkan list kosong', () async {
    final service = TaxonService(
      client: MockClient((_) async => http.Response('{"results": []}', 200)),
    );
    expect((await service.fetchTaxa(query: 'xyz')).items, isEmpty);
  });

  test('status bukan 200 melempar ApiException', () async {
    final service = TaxonService(
      client: MockClient((_) async => http.Response('error', 500)),
    );
    expect(service.fetchTaxa(), throwsA(isA<ApiException>()));
  });
}