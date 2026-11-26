import 'package:flutter/material.dart';

class PlayerAvatar extends StatelessWidget {
  const PlayerAvatar({
    super.key,
    required this.name,
    required this.number,
    required this.jerseyColor,
    this.secondaryColor = Colors.white,
    this.size = 46,
  });

  final String name;
  final int number;
  final Color jerseyColor;
  final Color secondaryColor;
  final double size;

  static const List<String> _photos = [
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
    'https://unsplash.com',
  ];

  @override
  Widget build(BuildContext context) {
    final hash = name.codeUnits.fold<int>(number * 13, (a, b) => a + b);
    final url = _photos[hash % _photos.length];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: jerseyColor,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 3)),
        ],
      ),
      child: ClipOval(
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (ctx, err, stack) => Container(
            color: jerseyColor,
            alignment: Alignment.center,
            child: Text('$number', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          ),
        ),
      ),
    );
  }
}
