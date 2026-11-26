import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductArt extends StatelessWidget {
  const ProductArt({
    super.key,
    required this.product,
    this.iconSize = 54,
    this.radius = 16,
  });

  final Product product;
  final double iconSize;
  final double radius;

  String _photoFor(Product p) {
    final n = p.name.toLowerCase();
    if (n.contains('ball')) {
      return 'https://wikimedia.org';
    }
    if (n.contains('scarf') || n.contains('flag')) {
      return 'https://pexels.com';
    }
    if (n.contains('cap') || n.contains('hat')) {
      return 'https://pexels.com';
    }
    if (n.contains('jacket') || n.contains('hoodie')) {
      return 'https://pexels.com';
    }
    if (n.contains('away') || n.contains('white')) {
      return 'https://pexels.com';
    }
    return 'https://pexels.com';
  }

  @override
  Widget build(BuildContext context) {
    final c = product.color;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            _photoFor(product),
            fit: BoxFit.cover,
            errorBuilder: (ctx, err, stack) => Container(
              color: c.withValues(alpha: 0.16),
              child: Icon(product.icon, size: iconSize, color: c),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.45)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 6,
            right: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(color: const Color(0xFFC8102E), borderRadius: BorderRadius.circular(8)),
              child: const Text('NEWROZ', style: TextStyle(color: Colors.white, fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 0.8)),
            ),
          ),
        ],
      ),
    );
  }
}
