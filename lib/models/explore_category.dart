/// Satu pilihan kategori di halaman Jelajah.
class ExploreCategory {
  final String label;
  final String? query;
  final int? taxonId;

  const ExploreCategory(this.label, {this.query, this.taxonId});
}

/// Daftar kategori yang tampil sebagai chip di halaman Jelajah.
const List<ExploreCategory> kCategories = [
  ExploreCategory('Semua'),
  ExploreCategory('Burung', taxonId: 3),
  ExploreCategory('Bunga', query: 'bunga'),
  ExploreCategory('Ikan', query: 'ikan'),
];