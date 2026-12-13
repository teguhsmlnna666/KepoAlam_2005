import 'package:flutter/material.dart';

/// Logo KepoAlam dari aset lokal (assets/images/logo.png).
class AppLogo extends StatelessWidget {
  final double size;

  const AppLogo({super.key, this.size = 88});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      semanticLabel: 'Logo KepoAlam',
      errorBuilder: (context, error, stackTrace) => Icon(
        Icons.eco,
        size: size,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}