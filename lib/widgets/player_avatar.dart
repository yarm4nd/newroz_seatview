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
    this.playerId,
  });

  final int? playerId;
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

  @override
  void didUpdateWidget(PlayerAvatar old) {
    super.didUpdateWidget(old);
    if (old.playerId != widget.playerId || old.name != widget.name) {
      _customImage = null;
      _load();
    }
  }

  Future<void> _load() async {
    final requested = widget.name;

    final prefs = await SharedPreferences.getInstance();
    if (!mounted || requested != widget.name) return;
    final b64 =
        prefs.getString('player_photo_${widget.name.trim().toLowerCase()}');
    if (b64 != null && b64.isNotEmpty && mounted) {
      setState(() => _customImage = MemoryImage(base64Decode(b64)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.playerId;
    const unavailable = {
      222686,
      229407,
      273206,
      88320,
      267017,
      236407,
      236409,
      273477
    };
    Widget fallback() => Center(
        child: Text(widget.number > 0 ? '${widget.number}' : widget.name[0],
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)));

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: widget.jerseyColor,
        border: Border.all(color: Colors.white, width: 2.2),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 6,
              offset: const Offset(0, 3))
        ],
      ),
      child: ClipOval(
        child: _customImage == null && (id == null || unavailable.contains(id))
            ? fallback()
            : Image(
                image: _customImage ?? AssetImage('assets/players/$id.png'),
                semanticLabel: widget.name,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => fallback()),
      ),
    );
  }
}
