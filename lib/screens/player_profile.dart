import '../data/player_facts.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';

class PlayerFacts extends StatelessWidget {
  const PlayerFacts({super.key, required this.id});
  final int id;
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleProvider>().language;
    String tr(String en, String ku, String ar) => lang == AppLanguage.english
        ? en
        : lang == AppLanguage.kurdish
            ? ku
            : ar;
    final p = playerFacts['$id'] as Map? ?? {};
    final birth = DateTime.tryParse(p['birthdate'] ?? '');
    final now = DateTime.now();
    final age = birth == null
        ? null
        : now.year -
            birth.year -
            ((now.month < birth.month ||
                    (now.month == birth.month && now.day < birth.day))
                ? 1
                : 0);
    final position = p['position'] ?? '—';
    final positions = {
      'Goalkeeper': ['گۆڵپارێز', 'حارس مرمى'],
      'Defender': ['بەرگریکار', 'مدافع'],
      'Midfielder': ['ناوەڕاست', 'وسط'],
      'Attacker': ['هێرشبەر', 'مهاجم'],
      'Coach': ['ڕاهێنەر', 'مدرب']
    };
    final rows = {
      tr('Age', 'تەمەن', 'العمر'): age?.toString() ?? '—',
      tr('Nationality', 'ڕەگەزنامە', 'الجنسية'): p['nationality'] ?? '—',
      tr('Position', 'پۆست', 'المركز'): lang == AppLanguage.english
          ? position
          : positions[position]?[lang == AppLanguage.kurdish ? 0 : 1] ??
              position
    };
    return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          for (final e in rows.entries)
            ListTile(dense: true, title: Text(e.key), trailing: Text(e.value)),
          Text(
              tr(
                  'Current season · All competitions',
                  'وەرزی ئێستا · هەموو پاڵەوانییەکان',
                  'الموسم الحالي · جميع البطولات'),
              style: const TextStyle(fontWeight: FontWeight.bold)),
          for (final label in [
            tr('Goals', 'گۆڵ', 'الأهداف'),
            tr('Assists', 'یارمەتی گۆڵ', 'التمريرات الحاسمة'),
            tr('Matches played', 'یارییەکان', 'المباريات')
          ])
            ListTile(
                dense: true, title: Text(label), trailing: const Text('—')),
          Text(tr(
              'Season totals unavailable from the roster source.',
              'ئاماری وەرز لە سەرچاوەکە بەردەست نییە.',
              'إجماليات الموسم غير متاحة من مصدر القائمة.'))
        ]));
  }
}
