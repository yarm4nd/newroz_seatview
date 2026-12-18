import '../widgets/team_crest.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/theme.dart';
import '../core/translator.dart';
import '../models/league_match.dart';
import '../providers/admin_provider.dart';
import '../providers/locale_provider.dart';
import 'match_detail_screen.dart';
import 'standings_screen.dart';

enum _Filter { all, newroz }

class MatchesScreen extends StatefulWidget {
  const MatchesScreen({super.key});
  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    final admin = context.watch<AdminProvider>();
    final matches = admin.matches
        .where((match) => _filter == _Filter.all || match.involvesNewroz)
        .toList();
    final items = _flatten(matches);

    return Scaffold(
      appBar:
          AppBar(title: Text(AppStrings.of(lang, 'league_title')), actions: [
        TextButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (ctx) => const StandingsScreen())),
            icon: const Icon(Icons.leaderboard, color: AppColors.emerald),
            label: Text(
                lang == AppLanguage.kurdish
                    ? '\u0695\u06CC\u0632\u0628\u06D5\u0646\u062F\u06CC'
                    : lang == AppLanguage.arabic
                        ? '\u0627\u0644\u062A\u0631\u062A\u064A\u0628'
                        : 'Table',
                style: const TextStyle(
                    color: AppColors.emerald, fontWeight: FontWeight.w800)))
      ]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: SegmentedButton<_Filter>(
                  segments: [
                    ButtonSegment(
                        value: _Filter.all,
                        label: Text(AppStrings.of(lang, 'all_matches')),
                        icon: const Icon(Icons.sports_soccer)),
                    ButtonSegment(
                        value: _Filter.newroz,
                        label: Text(AppStrings.of(lang, 'newroz')),
                        icon: const Icon(Icons.shield)),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (selection) =>
                      setState(() => _filter = selection.first),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                    '${matches.length} ${AppStrings.of(lang, 'matches_count')}',
                    style: theme.textTheme.bodySmall),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    if (item is DateTime) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                        child: Text(
                            Tr.text(lang,
                                DateFormat('EEEE, d MMMM y').format(item)),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800)),
                      );
                    }
                    final match = item as LeagueMatch;
                    final highlight = match.involvesNewroz;
                    final score = admin.scoreFor(match);
                    final time = score ??
                        (match.timeConfirmed
                            ? DateFormat('HH:mm').format(match.kickoff)
                            : Tr.text(lang, 'TBC'));
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      clipBehavior: Clip.antiAlias,
                      color: highlight
                          ? AppColors.emerald.withValues(alpha: 0.08)
                          : theme.colorScheme.surface,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                              color: highlight
                                  ? AppColors.emerald
                                  : theme.colorScheme.outlineVariant)),
                      child: ListTile(
                        onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                                builder: (_) =>
                                    MatchDetailScreen(match: match))),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        title: Row(children: [
                          Expanded(
                              child: Text(Tr.text(lang, match.home),
                                  textAlign: TextAlign.end,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700))),
                          TeamCrest(name: match.home, size: 26),
                          Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: Text(time,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: score != null
                                          ? AppColors.emerald
                                          : null))),
                          TeamCrest(name: match.away, size: 26),
                          Expanded(
                              child: Text(Tr.text(lang, match.away),
                                  textAlign: TextAlign.start,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700))),
                        ]),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.sports_soccer,
                                    size: 15, color: AppColors.emerald),
                                const SizedBox(width: 6),
                                Text(
                                  lang == AppLanguage.kurdish
                                      ? '\u0628\u06CC\u0646\u06CC\u0646\u06CC \u067E\u0644\u0627\u0646\u06CC \u06CC\u0627\u0631\u06CC\u06AF\u0627'
                                      : lang == AppLanguage.arabic
                                          ? '\u0639\u0631\u0636 \u062E\u0637\u0629 \u0627\u0644\u0645\u0644\u0639\u0628'
                                          : 'Tap to view pitch lineup',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                      color: AppColors.emerald,
                                      fontWeight: FontWeight.w700),
                                ),
                              ]),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Object> _flatten(List<LeagueMatch> matches) {
    final items = <Object>[];
    DateTime? currentDay;
    for (final match in matches) {
      if (currentDay != match.day) {
        currentDay = match.day;
        items.add(currentDay);
      }
      items.add(match);
    }
    return items;
  }
}
