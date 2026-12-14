import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/taxon.dart';

/// Error dari server dengan pesan siap tampil.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Hasil satu halaman daftar spesies.
class TaxaPage {
  final List<Taxon> items;
  final bool hasMore;

  TaxaPage({required this.items, required this.hasMore});
}

/// Mengambil data spesies dari iNaturalist.
class TaxonService {
  static const String _host = 'api.inaturalist.org';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  TaxonService({http.Client? client}) : _client = client ?? http.Client();

  /// Mengambil satu halaman daftar spesies.
  Future<TaxaPage> fetchTaxa({
    String? query,
    int? taxonId,
    int page = 1,
    int perPage = 200,
    bool onlyIndonesian = true,
  }) async {
    final uri = Uri.https(_host, '/v1/taxa', {
      'rank': 'species',
      'locale': 'id',
      'per_page': '$perPage',
      'page': '$page',
      if (query != null && query.trim().isNotEmpty) 'q': query.trim(),
      if (taxonId != null) 'taxon_id': '$taxonId',
    });

    try {
      final response = await _client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw ApiException('Server bermasalah (kode ${response.statusCode}).');
      }

      final body = jsonDecode(utf8.decode(response.bodyBytes));
      var items = (body['results'] as List<dynamic>)
          .map((e) => Taxon.fromJson(e as Map<String, dynamic>))
          .toList();

      if (onlyIndonesian) {
        items = items.where((t) => t.commonName != null).toList();
      }

      final total = (body['total_results'] as num?)?.toInt() ?? 0;
      return TaxaPage(items: items, hasMore: page * perPage < total);
    } on TimeoutException {
      throw ApiException('Koneksi terlalu lama. Coba lagi.');
    } on ApiException {
      rethrow;
    } on FormatException {
      throw ApiException('Data dari server tidak bisa dibaca.');
    } catch (_) {
      throw ApiException('Tidak ada koneksi internet.');
    }
  }
}