import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/explore_category.dart';
import '../models/taxon.dart';
import '../services/taxon_service.dart';

/// Keadaan pemuatan data.
enum LoadStatus { loading, data, empty, error }

/// Mengatur daftar spesies di halaman Jelajah.
class TaxonProvider extends ChangeNotifier {
  final TaxonService _service;

  TaxonProvider({TaxonService? service}) : _service = service ?? TaxonService();

  List<Taxon> _items = [];
  LoadStatus _status = LoadStatus.loading;
  String _errorMessage = '';
  bool _hasMore = false;
  bool _loadingMore = false;

  String _query = '';
  int? _taxonId;
  int _categoryIndex = 0; // -1 = sedang mencari (tidak ada chip terpilih)
  String _searchText = '';
  int _page = 0;
  int _requestId = 0;
  Timer? _debounce;
  bool _disposed = false;

  List<Taxon> get items => _items;
  LoadStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;
  int get categoryIndex => _categoryIndex;
  String get searchText => _searchText;

  /// Memilih kategori.
  Future<void> selectCategory(int index) {
    _debounce?.cancel();
    _categoryIndex = index;
    _searchText = '';
    final c = kCategories[index];
    return load(query: c.query, taxonId: c.taxonId);
  }

  /// Mencari spesies.
  Future<void> search(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.isEmpty) return selectCategory(0);
    _categoryIndex = -1;
    _searchText = q;
    return load(query: q);
  }

  /// Mencari otomatis setelah pengguna berhenti mengetik.
  void onSearchChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => search(text));
  }

  /// Memuat daftar spesies dari awal.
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
      if (myRequest != _requestId) return;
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

  /// Memuat ulang daftar spesies.
  Future<void> reload() => load(query: _query, taxonId: _taxonId);

  /// Memuat spesies tambahan.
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
      // gagal muat tambahan: data lama tetap tampil
    }
    _loadingMore = false;
    notifyListeners();
  }

  /// Mengambil halaman berikutnya dari server.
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
    _debounce?.cancel();
    super.dispose();
  }
}