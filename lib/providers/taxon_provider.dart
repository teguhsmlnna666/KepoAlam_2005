import 'package:flutter/foundation.dart';

import '../models/taxon.dart';
import '../services/taxon_service.dart';

enum LoadStatus { loading, data, empty, error }

class TaxonProvider extends ChangeNotifier {
  final TaxonService _service;

  TaxonProvider({TaxonService? service}) : _service = service ?? TaxonService();

  List<Taxon> _items = [];
  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';
  bool _hasMore = false;
  bool _loadingMore = false;

  // filter aktif, disimpan agar "coba lagi" dan "muat lebih banyak" konsisten
  String _query = '';
  int? _taxonId;
  int _page = 0;
  int _requestId = 0; // penanda permintaan terbaru
  bool _disposed = false;

  List<Taxon> get items => _items;
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;

  /// Muat ulang dari halaman 1 dengan filter tertentu.
  Future<void> load({String? query, int? taxonId}) async {
    _query = query ?? '';
    _taxonId = taxonId;
    _page = 0;
    _items = [];
    _hasMore = false;
    _status = LoadStatus.loading;
    final myRequest = ++_requestId;
    notifyListeners();

    try {
      final result = await _fetchNext();
      if (myRequest != _requestId) return; // sudah ada permintaan yang lebih baru
      _items = result.items;
      _hasMore = result.hasMore;
      _status = _items.isEmpty ? LoadStatus.empty : LoadStatus.data;
    } on ApiException catch (e) {
      if (myRequest != _requestId) return;
      _errorMessage = e.message;
      _status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// Dipakai tombol "Coba lagi": ulangi dengan filter yang sama.
  Future<void> reload() => load(query: _query, taxonId: _taxonId);

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore) return;
    _loadingMore = true;
    final myRequest = _requestId;
    notifyListeners();

    try {
      final result = await _fetchNext();
      if (myRequest != _requestId) return;
      _items = [..._items, ...result.items];
      _hasMore = result.hasMore;
    } on ApiException {
      // gagal muat tambahan: data lama tetap tampil, tombol tetap ada
    }
    _loadingMore = false;
    notifyListeners();
  }

  /// Ambil halaman berikutnya. Karena data difilter (hanya yang bernama
  /// Indonesia), satu halaman bisa kosong, jadi coba maksimal 3 halaman.
  Future<TaxaPage> _fetchNext() async {
    late TaxaPage result;
    var tries = 0;
    do {
      _page++;
      result = await _service.fetchTaxa(
        query: _query,
        taxonId: _taxonId,
        page: _page,
      );
      tries++;
    } while (result.items.isEmpty && result.hasMore && tries < 3);
    return result;
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}