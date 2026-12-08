import '../utils/label_id.dart';

class Taxon {
  final int id;
  final String name; // nama ilmiah
  final String rank;
  final String? commonName; // nama Indonesia (bisa null)
  final String? englishName;
  final String? iconicTaxonName;
  final int observationsCount;
  final int? completeSpeciesCount;
  final String? photoUrl;
  final String? photoAttribution;
  final String? wikipediaUrl;
  final bool extinct;

  Taxon({
    required this.id,
    required this.name,
    required this.rank,
    this.commonName,
    this.englishName,
    this.iconicTaxonName,
    required this.observationsCount,
    this.completeSpeciesCount,
    this.photoUrl,
    this.photoAttribution,
    this.wikipediaUrl,
    this.extinct = false,
  });

  /// Nama yang tampil di kartu: nama Indonesia, kalau tidak ada nama ilmiah.
  String get displayName => commonName ?? name;

  String get rankText => rankLabel(rank);

  String get kategoriText => kategoriLabel(iconicTaxonName);

  factory Taxon.fromJson(Map<String, dynamic> json) {
    final photo = json['default_photo'] as Map<String, dynamic>?;
    final wiki = json['wikipedia_url'] as String?;

    return Taxon(
      id: json['id'] as int,
      name: json['name'] as String,
      rank: json['rank'] as String,
      commonName: json['preferred_common_name'] as String?,
      englishName: json['english_common_name'] as String?,
      iconicTaxonName: json['iconic_taxon_name'] as String?,
      observationsCount: (json['observations_count'] as num?)?.toInt() ?? 0,
      completeSpeciesCount: (json['complete_species_count'] as num?)?.toInt(),
      photoUrl: photo?['medium_url'] as String?,
      photoAttribution: photo?['attribution'] as String?,
      wikipediaUrl: wiki?.replaceFirst('http://', 'https://'),
      extinct: json['extinct'] as bool? ?? false,
    );
  }
}