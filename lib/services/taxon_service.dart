import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/taxon.dart';

/// Error yang pesannya aman ditampilkan langsung ke pengguna.
class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class TaxonService {
  static const String _host = 'api.inaturalist.org';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;

  /// [client] bisa diganti saat pengujian (MockClient).
  TaxonService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Taxon>> fetchTaxa({
    String? query,
    int? taxonId,
    int perPage = 200,
    bool onlyIndonesian = true,
  }) async {
    final uri = Uri.https(_host, '/v1/taxa', {
      'rank': 'species',
      'locale': 'id',
      'per_page': '$perPage',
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
      final results = (body['results'] as List<dynamic>)
          .map((e) => Taxon.fromJson(e as Map<String, dynamic>))
          .toList();

      if (onlyIndonesian) {
        return results.where((t) => t.commonName != null).toList();
      }
      return results;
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