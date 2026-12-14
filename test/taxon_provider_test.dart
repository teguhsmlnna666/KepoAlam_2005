import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kepoalam_2005/providers/taxon_provider.dart';
import 'package:kepoalam_2005/services/taxon_service.dart';

/// Membuat provider dengan balasan server palsu.
TaxonProvider buatProvider(http.Response Function() balasan) {
  return TaxonProvider(
    service: TaxonService(client: MockClient((_) async => balasan())),
  );
}

void main() {
  final satuData = jsonEncode({
    'total_results': 1,
    'results': [
      {
        'id': 1,
        'name': 'Pycnonotus aurigaster',
        'rank': 'species',
        'preferred_common_name': 'Kutilang',
        'observations_count': 10,
      },
    ],
  });

  test('load sukses -> status data', () async {
    final p = buatProvider(() => http.Response(satuData, 200));
    await p.load();
    expect(p.status, LoadStatus.data);
    expect(p.items.length, 1);
  });

  test('hasil kosong -> status empty', () async {
    final p = buatProvider(() => http.Response('{"results": []}', 200));
    await p.load();
    expect(p.status, LoadStatus.empty);
  });

  test('server error -> status error dengan pesan', () async {
    final p = buatProvider(() => http.Response('x', 500));
    await p.load();
    expect(p.status, LoadStatus.error);
    expect(p.errorMessage, contains('Server'));
  });

    test('selectCategory(Burung) mengirim taxon_id=3', () async {
    late Uri dipakai;
    final p = TaxonProvider(
      service: TaxonService(
        client: MockClient((req) async {
          dipakai = req.url;
          return http.Response(satuData, 200);
        }),
      ),
    );
    await p.selectCategory(1);
    expect(dipakai.queryParameters['taxon_id'], '3');
    expect(p.categoryIndex, 1);
  });

  test('search mengirim q dan mengosongkan pilihan chip', () async {
    late Uri dipakai;
    final p = TaxonProvider(
      service: TaxonService(
        client: MockClient((req) async {
          dipakai = req.url;
          return http.Response(satuData, 200);
        }),
      ),
    );
    await p.search('kutilang');
    expect(dipakai.queryParameters['q'], 'kutilang');
    expect(p.categoryIndex, -1);
    expect(p.searchText, 'kutilang');
  });
}