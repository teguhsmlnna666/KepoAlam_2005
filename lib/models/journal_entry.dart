import 'taxon.dart';

/// Satu catatan spesies di jurnal.
class JournalEntry {
  final int? id; // null sebelum disimpan (diisi otomatis oleh SQLite)
  final String uid; // pemilik jurnal
  final int taxonId;
  final String commonName;
  final String scientificName;
  final String category;
  final String? photoUrl;
  final String note;
  final DateTime seenAt;

  const JournalEntry({
    this.id,
    required this.uid,
    required this.taxonId,
    required this.commonName,
    required this.scientificName,
    required this.category,
    this.photoUrl,
    this.note = '',
    required this.seenAt,
  });

  /// Membuat jurnal baru dari spesies.
  factory JournalEntry.fromTaxon(Taxon taxon, String uid) => JournalEntry(
        uid: uid,
        taxonId: taxon.id,
        commonName: taxon.displayName,
        scientificName: taxon.name,
        category: taxon.kategoriText,
        photoUrl: taxon.photoUrl,
        seenAt: DateTime.now(),
      );

  /// Membuat jurnal dari data database.
  factory JournalEntry.fromMap(Map<String, Object?> map) => JournalEntry(
        id: map['id'] as int,
        uid: map['uid'] as String,
        taxonId: map['taxon_id'] as int,
        commonName: map['common_name'] as String,
        scientificName: map['scientific_name'] as String,
        category: map['category'] as String,
        photoUrl: map['photo_url'] as String?,
        note: map['note'] as String,
        seenAt: DateTime.fromMillisecondsSinceEpoch(map['seen_at'] as int),
      );

  /// Mengubah jurnal menjadi data untuk database.
  Map<String, Object?> toMap() => {
        'uid': uid,
        'taxon_id': taxonId,
        'common_name': commonName,
        'scientific_name': scientificName,
        'category': category,
        'photo_url': photoUrl,
        'note': note,
        'seen_at': seenAt.millisecondsSinceEpoch,
      };

  /// Menyalin jurnal dengan id atau catatan baru.
  JournalEntry copyWith({int? id, String? note}) => JournalEntry(
        id: id ?? this.id,
        uid: uid,
        taxonId: taxonId,
        commonName: commonName,
        scientificName: scientificName,
        category: category,
        photoUrl: photoUrl,
        note: note ?? this.note,
        seenAt: seenAt,
      );
}