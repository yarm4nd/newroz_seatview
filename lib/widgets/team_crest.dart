import '../data/squad.dart';
import 'package:flutter/material.dart';

class TeamCrest extends StatelessWidget {
  const TeamCrest({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final key = SquadData.crests[SquadData.canonical(name)];
    if (key != null)
      return Image.asset('assets/crests/$key.png',
          width: size, height: size, fit: BoxFit.contain, semanticLabel: name);
    final spec = _CrestSpec.forTeam(name);

    if (spec.isNewroz)
      return Image.asset('assets/products/newroz_crest.png',
          width: size, height: size, semanticLabel: name);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: spec.primary, width: size * 0.06),
        boxShadow: [
          BoxShadow(
            color: spec.primary.withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.all(size * 0.08),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [spec.primary, spec.secondary],
          ),
        ),
        child: Center(
          child: spec.isNewroz
              ? Icon(Icons.local_fire_department,
                  color: Colors.white, size: size * 0.50)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(spec.icon, color: spec.accent, size: size * 0.28),
                    Text(
                      spec.code,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: size * 0.20,
                        letterSpacing: 0.4,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _CrestSpec {
  const _CrestSpec({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.code,
    required this.icon,
    this.isNewroz = false,
  });

  final Color primary;
  final Color secondary;
  final Color accent;
  final String code;
  final IconData icon;
  final bool isNewroz;

  static _CrestSpec forTeam(String raw) {
    final n = raw.trim().toLowerCase();

    if (n.contains('newroz') || n.contains('نەورۆز') || n.contains('نوروز')) {
      return const _CrestSpec(
        primary: Color(0xFFC8102E),
        secondary: Color(0xFF8B0018),
        accent: Colors.white,
        code: 'NSC',
        icon: Icons.local_fire_department,
        isNewroz: true,
      );
    }
    if (n.contains('shorta') || n.contains('شورتە') || n.contains('الشرطة')) {
      return const _CrestSpec(
        primary: Color(0xFF15803D),
        secondary: Color(0xFF064E3B),
        accent: Color(0xFFFACC15),
        code: 'SHR',
        icon: Icons.music_note,
      );
    }
    if (n.contains('zawra') || n.contains('زەورا') || n.contains('الزوراء')) {
      return const _CrestSpec(
        primary: Color(0xFF111827),
        secondary: Color(0xFF374151),
        accent: Colors.white,
        code: 'ZWR',
        icon: Icons.wb_sunny_outlined,
      );
    }
    if (n.contains('jawiya') || n.contains('جەوییە') || n.contains('الجوية')) {
      return const _CrestSpec(
        primary: Color(0xFF1D4ED8),
        secondary: Color(0xFF1E3A8A),
        accent: Color(0xFFFACC15),
        code: 'QWJ',
        icon: Icons.flight,
      );
    }
    if (n.contains('karma') || n.contains('کەرمە') || n.contains('الكرمة')) {
      return const _CrestSpec(
        primary: Color(0xFFEA580C),
        secondary: Color(0xFF9A3412),
        accent: Colors.white,
        code: 'KRM',
        icon: Icons.shield,
      );
    }
    if (n.contains('erbil') || n.contains('هەولێر') || n.contains('أربيل')) {
      return const _CrestSpec(
        primary: Color(0xFFB45309),
        secondary: Color(0xFF78350F),
        accent: Color(0xFFFDE047),
        code: 'ERB',
        icon: Icons.castle,
      );
    }
    if (n.contains('duhok') || n.contains('دهۆک') || n.contains('دهوك')) {
      return const _CrestSpec(
        primary: Color(0xFF0284C7),
        secondary: Color(0xFF0369A1),
        accent: Color(0xFFFACC15),
        code: 'DHK',
        icon: Icons.terrain,
      );
    }
    if (n.contains('zakho') || n.contains('زاخۆ') || n.contains('زاخو')) {
      return const _CrestSpec(
        primary: Color(0xFFDC2626),
        secondary: Color(0xFF7F1D1D),
        accent: Colors.white,
        code: 'ZKH',
        icon: Icons.sports_soccer,
      );
    }
    if (n.contains('talaba') || n.contains('تەڵەبە') || n.contains('الطلبة')) {
      return const _CrestSpec(
        primary: Color(0xFF2563EB),
        secondary: Color(0xFF1D4ED8),
        accent: Colors.white,
        code: 'TLB',
        icon: Icons.school,
      );
    }
    if (n.contains('najaf') || n.contains('نەجەف') || n.contains('النجف')) {
      return const _CrestSpec(
        primary: Color(0xFF0EA5E9),
        secondary: Color(0xFF0369A1),
        accent: Colors.white,
        code: 'NJF',
        icon: Icons.star,
      );
    }

    final clean = raw.replaceAll(RegExp(r'[^A-Za-z\u0600-\u06FF]'), '');
    final initials = clean.isEmpty
        ? 'FC'
        : clean
            .substring(0, clean.length >= 3 ? 3 : clean.length)
            .toUpperCase();
    return _CrestSpec(
      primary: const Color(0xFF334155),
      secondary: const Color(0xFF0F172A),
      accent: const Color(0xFFFACC15),
      code: initials,
      icon: Icons.shield,
    );
  }
}
