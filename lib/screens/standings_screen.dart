import '../data/squad.dart';
import 'squad_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/translator.dart';
import '../providers/admin_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/team_crest.dart';

class StandingsScreen extends StatelessWidget {
  const StandingsScreen({super.key});

  String _tr(AppLanguage lang, String en, String ku, String ar) {
    if (lang == AppLanguage.kurdish) return ku;
    if (lang == AppLanguage.arabic) return ar;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    final rows = context.watch<AdminProvider>().standings;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tr(
            lang,
            'Iraq Stars League Table',
            '\u0695\u06CC\u0632\u0628\u06D5\u0646\u062F\u06CC \u062E\u0648\u0644\u06CC \u0626\u06D5\u0633\u062A\u06CE\u0631\u06D5\u06A9\u0627\u0646',
            '\u062C\u062F\u0648\u0644 \u062F\u0648\u0631\u064A \u0646\u062C\u0648\u0645 \u0627\u0644\u0639\u0631\u0627\u0642')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: theme.colorScheme.outlineVariant)),
                child: Column(
                  children: [
                    Container(
                      color: AppColors.emerald.withValues(alpha: 0.14),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          const SizedBox(
                              width: 26,
                              child: Text('#',
                                  style:
                                      TextStyle(fontWeight: FontWeight.w900))),
                          Expanded(
                              child: Text(
                                  _tr(lang, 'Club', '\u06CC\u0627\u0646\u06D5',
                                      '\u0627\u0644\u0646\u0627\u062F\u064A'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900))),
                          SizedBox(
                              width: 30,
                              child: Text(_tr(lang, 'P', '\u06CC', '\u0644'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800))),
                          SizedBox(
                              width: 30,
                              child: Text(_tr(lang, 'W', '\u0628', '\u0641'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800))),
                          SizedBox(
                              width: 30,
                              child: Text(
                                  _tr(lang, 'D', '\u06CC\u06D5', '\u062A'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800))),
                          SizedBox(
                              width: 30,
                              child: Text(_tr(lang, 'L', '\u062F', '\u062E'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800))),
                          SizedBox(
                              width: 36,
                              child: Text(_tr(lang, 'GD', '+/-', '+/-'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800))),
                          SizedBox(
                              width: 38,
                              child: Text(
                                  _tr(lang, 'Pts', '\u062E\u0627\u06B5',
                                      '\u0646'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.emerald))),
                        ],
                      ),
                    ),
                    for (var i = 0; i < rows.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      Container(
                        color: rows.elementAt(i).team == 'Newroz'
                            ? AppColors.emerald.withValues(alpha: 0.14)
                            : null,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 26,
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: i < 2 ? AppColors.emerald : null),
                              ),
                            ),
                            InkWell(
                                onTap:
                                    SquadData.rosters.containsKey(rows[i].team)
                                        ? () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                                builder: (_) => SquadScreen(
                                                    team: rows[i].team)))
                                        : null,
                                child: TeamCrest(name: rows[i].team, size: 28)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                Tr.text(lang, rows.elementAt(i).team),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontWeight:
                                        rows.elementAt(i).team == 'Newroz'
                                            ? FontWeight.w900
                                            : FontWeight.w700),
                              ),
                            ),
                            SizedBox(
                                width: 30,
                                child: Text('${rows.elementAt(i).played}',
                                    textAlign: TextAlign.center)),
                            SizedBox(
                                width: 30,
                                child: Text('${rows.elementAt(i).won}',
                                    textAlign: TextAlign.center)),
                            SizedBox(
                                width: 30,
                                child: Text('${rows.elementAt(i).drawn}',
                                    textAlign: TextAlign.center)),
                            SizedBox(
                                width: 30,
                                child: Text('${rows.elementAt(i).lost}',
                                    textAlign: TextAlign.center)),
                            SizedBox(
                                width: 36,
                                child: Directionality(
                                    textDirection: TextDirection.ltr,
                                    child: Text(
                                        '${rows.elementAt(i).gd >= 0 ? '+' : ''}${rows.elementAt(i).gd}',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(fontSize: 12)))),
                            SizedBox(
                                width: 38,
                                child: Text('${rows.elementAt(i).points}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.emerald))),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
