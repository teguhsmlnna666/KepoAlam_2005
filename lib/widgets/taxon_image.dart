import 'package:flutter/material.dart';

/// Gambar spesies.
class TaxonImage extends StatelessWidget {
  final String? url;
  final double height;

  const TaxonImage({super.key, required this.url, required this.height});

  @override
  Widget build(BuildContext context) {
    final address = url;
    if (address == null) {
      return _placeholder(context, Icons.eco_outlined);
    }

    return Image.network(
      address,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        final total = progress.expectedTotalBytes;
        return SizedBox(
          height: height,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              value: total == null ? null : progress.cumulativeBytesLoaded / total,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) =>
          _placeholder(context, Icons.broken_image_outlined),
    );
  }

  /// Gambar pengganti.
  Widget _placeholder(BuildContext context, IconData icon) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: height,
      width: double.infinity,
      color: scheme.primaryContainer,
      child: Icon(icon, size: 36, color: scheme.onPrimaryContainer),
    );
  }
}