import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../core/update_text.dart';

class ProductArt extends StatelessWidget {
  const ProductArt(
      {super.key, required this.product, this.iconSize = 54, this.radius = 16});
  final Product product;
  final double iconSize, radius;
  static const cells = {
    'junior-training': 2,
    'junior-hoodie': 3,
    'mini-flag': 6,
    'home-jersey': 0,
    'kids-jersey': 0,
    'away-jersey': 1,
    'training-top': 2,
    'hoodie': 3,
    'cap': 4,
    'scarf': 5,
    'flag': 6,
    'ball': 7,
    'keychain': 8
  };
  @override
  Widget build(BuildContext context) {
    if (product.photo != null)
      return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Image.memory(base64Decode(product.photo!),
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => Icon(product.icon)));
    final i = cells[product.id];
    return Semantics(
        image: true,
        label: local(context, product.name),
        child: ClipRRect(
            borderRadius: BorderRadius.circular(radius),
            child: ColoredBox(
                color: const Color(0xffdedee0),
                child: Center(
                    child: i == null
                        ? Icon(product.icon,
                            size: iconSize, color: product.color)
                        : FittedBox(
                            fit: BoxFit.contain,
                            child: SizedBox(
                                width: 418,
                                height: 418,
                                child: ClipRect(
                                    child: OverflowBox(
                                        alignment: Alignment(
                                            (i % 3) - 1.0, (i ~/ 3) - 1.0),
                                        minWidth: 1254,
                                        maxWidth: 1254,
                                        minHeight: 1254,
                                        maxHeight: 1254,
                                        child: Image.asset(
                                            'assets/products/newroz_catalog.png',
                                            excludeFromSemantics: true)))))))));
  }
}
