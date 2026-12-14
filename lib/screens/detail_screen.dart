import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/taxon.dart';
import '../widgets/taxon_image.dart';
import 'package:provider/provider.dart';
import '../providers/journal_provider.dart';

/// Halaman detail satu spesies.
class DetailScreen extends StatelessWidget {
  final Taxon taxon; // diterima lewat constructor

  const DetailScreen({super.key, required this.taxon});

  /// Menulis angka dengan titik ribuan.
  static String _angka(int n) => n
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.');

  /// Membuka tautan Wikipedia.
  Future<void> _bukaWikipedia(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Tidak bisa membuka Wikipedia.')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tidak bisa membuka Wikipedia.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final wiki = taxon.wikipediaUrl;
    final englishName = taxon.englishName;
    final jumlahSpesies = taxon.completeSpeciesCount;
    final journal = context.watch<JournalProvider>();
    final saved = journal.isSaved(taxon.id);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Hero(
                  tag: 'taxon-${taxon.id}',
                  child: TaxonImage(url: taxon.photoUrl, height: 340),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: IconButton.filled(
                      tooltip: 'Kembali',
                      style: IconButton.styleFrom(
                        backgroundColor: scheme.surface,
                        foregroundColor: scheme.onSurface,
                      ),
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                    ),
                  ),
                ),
              ],
            ),
            Transform.translate(
              offset: const Offset(0, -24),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      taxon.displayName,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      taxon.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontStyle: FontStyle.italic,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (englishName != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          'Nama Inggris: $englishName',
                          style: TextStyle(
                            fontSize: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _Label(
                          taxon.kategoriText,
                          background: scheme.primary,
                          foreground: scheme.onPrimary,
                        ),
                        _Label(
                          taxon.rankText,
                          background: scheme.secondary,
                          foreground: scheme.onSecondary,
                        ),
                        if (taxon.extinct)
                          _Label(
                            'Punah',
                            background: scheme.error,
                            foreground: scheme.onError,
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            value: _angka(taxon.observationsCount),
                            label: 'pengamatan',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: jumlahSpesies != null
                              ? _StatCard(
                                  value: _angka(jumlahSpesies),
                                  label: 'spesies di dalamnya',
                                )
                              : _StatCard(
                                  value: taxon.kategoriText,
                                  label: 'kelompok',
                                ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (wiki != null) ...[
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: OutlinedButton(
                          onPressed: () => _bukaWikipedia(context, wiki),
                          child: const Text('Baca di Wikipedia'),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: saved
                            ? null
                            : () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final jurnal = context.read<JournalProvider>();
                                await jurnal.add(taxon);
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text('Disimpan ke jurnal.'),
                                  ),
                                );
                              },
                        child: Text(
                          saved ? 'Sudah ada di jurnal' : 'Simpan ke jurnal',
                        ),
                      ),
                    ),
                    if (taxon.photoUrl != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Foto: ${taxon.photoAttribution ?? 'iNaturalist'}. '
                        'Sumber: iNaturalist.org',
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Label kecil berwarna.
class _Label extends StatelessWidget {
  final String text;
  final Color background;
  final Color foreground;

  const _Label(this.text, {required this.background, required this.foreground});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    );
  }
}

/// Kartu angka statistik.
class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}