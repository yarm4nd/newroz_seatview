import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PlayerAvatar extends StatefulWidget {
  const PlayerAvatar({
    super.key,
    required this.name,
    required this.number,
    required this.jerseyColor,
    this.size = 48,
  });

  final String name;
  final int number;
  final Color jerseyColor;
  final double size;

  @override
  State<PlayerAvatar> createState() => _PlayerAvatarState();
}

class _PlayerAvatarState extends State<PlayerAvatar> {
  ImageProvider? _customImage;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final b64 = prefs.getString('player_photo_${widget.name.trim().toLowerCase()}');
    if (b64 != null && b64.isNotEmpty && mounted) {
      setState(() => _customImage = MemoryImage(base64Decode(b64)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hash = widget.name.codeUnits.fold<int>(widget.number * 7, (a, b) => a + b);
    final idx = (hash % 85) + 1;
    final url = 'https://randomuser.me';

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.jerseyColor,
        border: Border.all(color: Colors.white, width: 2.2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 6, offset: const Offset(0, 3))],
      ),
      child: ClipOval(
        child: _customImage != null
            ? Image(image: _customImage!, width: widget.size, height: widget.size, fit: BoxFit.cover)
            : Image.network(
                url,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.cover,
                errorBuilder: (ctx, err, stack) => Container(
                  color: widget.jerseyColor,
                  alignment: Alignment.center,
                  child: Text('${widget.number}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                ),
              ),
      ),
    );
  }
}
