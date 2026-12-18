import 'squad_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/translator.dart';
import '../data/squad.dart';
import '../data/team_lineups.dart';
import '../models/league_match.dart';
import '../providers/admin_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/player_avatar.dart';
import '../widgets/team_crest.dart';
import 'stadium_screen.dart';
import 'ticket_stores_screen.dart';

class MatchDetailScreen extends StatefulWidget {
  const MatchDetailScreen({super.key, required this.match});
  final LeagueMatch match;

  @override
  State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  int _selectedTeam = 0;

  String _tr(AppLanguage lang, String en, String ku, String ar) {
    if (lang == AppLanguage.kurdish) return ku;
    if (lang == AppLanguage.arabic) return ar;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    final admin = context.watch<AdminProvider>();
    final match = widget.match;
    final score = admin.scoreFor(match);
    final goals = admin.goalsFor(match);
    final reminded = admin.hasReminder(match);
    final minsToKickoff = match.kickoff.difference(DateTime.now()).inMinutes;

    final canBuyTickets = match.isNewrozHome && minsToKickoff > 10;

    final homeLineup = TeamLineupsData.forTeam(match.home);
    final awayLineup = TeamLineupsData.forTeam(match.away);
    final activeLineup = _selectedTeam == 0 ? homeLineup : awayLineup;
    final showLineup = minsToKickoff <= 10 && activeLineup.players.length == 11;
    final activeTeamName = _selectedTeam == 0 ? match.home : match.away;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tr(
            lang,
            'Match Details & Line-Up',
            '\u0632\u0627\u0646\u06CC\u0627\u0631\u06CC \u06CC\u0627\u0631\u06CC \u0648 \u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5',
            '\u062A\u0641\u0627\u0635\u064A\u0644 \u0627\u0644\u0645\u0628\u0627\u0631\u0627\u0629 \u0648\u0627\u0644\u062A\u0634\u0643\u064A\u0644\u0629')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: theme.colorScheme.outlineVariant)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(children: [
                          TeamCrest(name: match.home, size: 50),
                          const SizedBox(height: 6),
                          Text(Tr.text(lang, match.home),
                              textAlign: TextAlign.center,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(homeLineup.formation,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: homeLineup.primaryColor))),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(children: [
                          Text(
                            score ??
                                (match.timeConfirmed
                                    ? DateFormat('HH:mm').format(match.kickoff)
                                    : Tr.text(lang, 'TBC')),
                            style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                color:
                                    score != null ? AppColors.emerald : null),
                          ),
                          Text(
                              Tr.text(
                                  lang,
                                  DateFormat('EEE, d MMM')
                                      .format(match.kickoff)),
                              style: theme.textTheme.bodySmall),
                        ]),
                      ),
                      Expanded(
                        child: Column(children: [
                          TeamCrest(name: match.away, size: 50),
                          const SizedBox(height: 6),
                          Text(Tr.text(lang, match.away),
                              textAlign: TextAlign.center,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800)),
                          Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(awayLineup.formation,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      color: awayLineup.primaryColor))),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (SquadData.rosters
                  .containsKey(SquadData.canonical(activeTeamName)))
                TextButton.icon(
                    onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => SquadScreen(team: activeTeamName))),
                    icon: const Icon(Icons.groups),
                    label: Text(_tr(
                        lang, 'View squads', 'بینینی تیمەکان', 'عرض الفرق'))),
              if (showLineup) ...[
                SegmentedButton<int>(
                  segments: [
                    ButtonSegment(
                        value: 0,
                        label: Text(Tr.text(lang, match.home)),
                        icon: const Icon(Icons.shield)),
                    ButtonSegment(
                        value: 1,
                        label: Text(Tr.text(lang, match.away)),
                        icon: const Icon(Icons.sports_soccer)),
                  ],
                  selected: {_selectedTeam},
                  onSelectionChanged: (s) =>
                      setState(() => _selectedTeam = s.first),
                ),
                const SizedBox(height: 12),
                _LineupGraphicBoard(
                  rawTeamName: activeTeamName,
                  teamName: Tr.text(lang, activeTeamName).toUpperCase(),
                  lineup: activeLineup,
                  lang: lang,
                  formation: activeLineup.formation,
                  badgeLabel: _tr(
                      lang, 'SAMPLE XI', 'نموونەی پێکهاتە', 'تشكيلة مقترحة'),
                ),
              ] else
                Card(
                  elevation: 0,
                  color: AppColors.emerald.withValues(alpha: 0.08),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: const BorderSide(color: AppColors.emerald)),
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(
                      children: [
                        const CircleAvatar(
                            backgroundColor: AppColors.emerald,
                            child: Icon(Icons.schedule, color: Colors.white)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  _tr(
                                      lang,
                                      'Line-Up Not Announced Yet',
                                      '\u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5\u06CC \u06CC\u0627\u0631\u06CC \u0647\u06CE\u0634\u062A\u0627 \u0695\u0627\u0646\u06D5\u06AF\u06D5\u06CC\u06D5\u0646\u0631\u0627\u0648\u06D5',
                                      '\u0644\u0645 \u062A\u0639\u0644\u0646 \u0627\u0644\u062A\u0634\u0643\u064A\u0644\u0629 \u0628\u0639\u062F'),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15)),
                              const SizedBox(height: 4),
                              Text(_tr(
                                  lang,
                                  'Sample lineups appear 10 minutes before kickoff.',
                                  'نموونەی پێکهاتە ١٠ خولەک پێش یاری دەردەکەوێت.',
                                  'تظهر تشكيلة مقترحة قبل المباراة بعشر دقائق.')),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: theme.colorScheme.outlineVariant)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          _tr(
                              lang,
                              'Match Details',
                              '\u0632\u0627\u0646\u06CC\u0627\u0631\u06CC \u06CC\u0627\u0631\u06CC',
                              '\u062A\u0641\u0627\u0635\u064A\u0644 \u0627\u0644\u0645\u0628\u0627\u0631\u0627\u0629'),
                          style: theme.textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const Divider(height: 20),
                      _DetailLine(
                          Icons.stadium_outlined,
                          _tr(
                              lang,
                              'Stadium',
                              '\u06CC\u0627\u0631\u06CC\u06AF\u0627',
                              '\u0627\u0644\u0645\u0644\u0639\u0628'),
                          match.isNewrozHome
                              ? Tr.text(lang, AppConstants.venue)
                              : Tr.text(lang, match.home)),
                      _DetailLine(
                          Icons.groups_outlined,
                          _tr(
                              lang,
                              'Capacity',
                              '\u062C\u06CE\u06AF\u0627\u06CC \u0647\u0627\u0646\u062F\u06D5\u0631\u0627\u0646',
                              '\u0633\u0639\u0629 \u0627\u0644\u0645\u0644\u0639\u0628'),
                          '14,500'),
                      _DetailLine(
                          Icons.sports,
                          _tr(
                              lang,
                              'Coach',
                              '\u0695\u0627\u0647\u06CE\u0646\u06D5\u0631',
                              '\u0627\u0644\u0645\u062F\u0631\u0628'),
                          SquadData.rosters[SquadData.canonical(activeTeamName)]
                                  ?.first.name ??
                              '—'),
                      if (goals.isNotEmpty) ...[
                        const Divider(height: 16),
                        for (final g in goals)
                          Padding(
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              child: Row(children: [
                                const Icon(Icons.sports_soccer,
                                    size: 16, color: AppColors.emerald),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(g,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700)))
                              ]))
                      ],
                    ],
                  ),
                ),
              ),
              if (minsToKickoff > 10) ...[
                OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44)),
                    onPressed: () => admin.toggleReminder(match),
                    icon: Icon(reminded
                        ? Icons.notifications_active
                        : Icons.notifications_none),
                    label: Text(reminded
                        ? _tr(
                            lang,
                            '10-Min Line-Up Reminder On ✓',
                            '\u0626\u0627\u06AF\u0627\u062F\u0627\u0631\u06A9\u0631\u062F\u0646\u06D5\u0648\u06D5 \u06A9\u0627\u0631\u0627\u06CC\u06D5 ✓',
                            '\u0627\u0644\u062A\u0630\u0643\u064A\u0631 \u0645\u0641\u0639\u0644 ✓')
                        : _tr(
                            lang,
                            'Notify me 10 min before kick-off',
                            '\u0626\u0627\u06AF\u0627\u062F\u0627\u0631\u0645 \u0628\u06A9\u06D5\u0631\u06D5\u0648\u06D5 \u0661\u0660 \u062E\u0648\u0644\u06D5\u06A9 \u067E\u06CE\u0634 \u06CC\u0627\u0631\u06CC',
                            '\u0630\u0643\u0631\u0646\u064A \u0642\u0628\u0644 \u0661\u0660 \u062F\u0642\u0627\u0626\u0642'))),
                const SizedBox(height: 10)
              ],
              if (canBuyTickets) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (ctx) => StadiumScreen(match: match))),
                  icon: const Icon(Icons.event_seat),
                  label: Text(AppStrings.of(lang, 'book_tickets')),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(46)),
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (ctx) => const TicketStoresScreen())),
                  icon: const Icon(Icons.storefront_outlined),
                  label: Text(_tr(
                      lang,
                      'Buy physical tickets (Stores & Map)',
                      '\u06A9\u0695\u06CC\u0646\u06CC \u0628\u0644\u06CC\u062A\u06CC \u06A9\u0627\u063A\u06D5\u0632 (\u0641\u0631\u06C6\u0634\u06AF\u0627 \u0648 \u0646\u06D5\u062E\u0634\u06D5)',
                      '\u0634\u0631\u0627\u0621 \u062A\u0630\u0627\u0643\u0631 \u0648\u0631\u0642\u064A\u0629 (\u0627\u0644\u0645\u062A\u0627\u062C\u0631 \u0648\u0627\u0644\u062E\u0631\u064A\u0637\u0629)')),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LineupGraphicBoard extends StatelessWidget {
  const _LineupGraphicBoard({
    required this.rawTeamName,
    required this.teamName,
    required this.lineup,
    required this.lang,
    required this.formation,
    required this.badgeLabel,
  });
  final String rawTeamName;
  final String teamName;
  final TeamLineup lineup;
  final AppLanguage lang;
  final String formation;
  final String badgeLabel;
  @override
  Widget build(BuildContext context) {
    final p = lineup.players;
    final rows = lineup.formation == '4-2-3-1'
        ? [
            [p.elementAt(10)],
            [p.elementAt(7), p.elementAt(8), p.elementAt(9)],
            [p.elementAt(5), p.elementAt(6)],
            [p.elementAt(1), p.elementAt(2), p.elementAt(3), p.elementAt(4)],
            [p.elementAt(0)],
          ]
        : [
            [p.elementAt(8), p.elementAt(10), p.elementAt(9)],
            [p.elementAt(5), p.elementAt(6), p.elementAt(7)],
            [p.elementAt(1), p.elementAt(2), p.elementAt(3), p.elementAt(4)],
            [p.elementAt(0)],
          ];
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              lineup.accentColor,
              const Color(0xFF0A1128),
              lineup.primaryColor
            ]),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.28),
              blurRadius: 18,
              offset: const Offset(0, 8))
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              TeamCrest(name: rawTeamName, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(teamName,
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 16)),
                    Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(formation,
                            style: const TextStyle(
                                color: Color(0xFFFACC15),
                                fontWeight: FontWeight.w800,
                                fontSize: 12))),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(10)),
                child: Text(badgeLabel,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 10)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 490,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF14532D),
                    Color(0xFF166534),
                    Color(0xFF15803D),
                    Color(0xFF14532D)
                  ]),
              border: Border.all(color: Colors.white70, width: 2),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                    child: CustomPaint(painter: _PitchMarkingsPainter())),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final row in rows)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            for (final player in row)
                              Expanded(
                                  child: _PlayerCardBadge(
                                      player: player,
                                      lang: lang,
                                      borderColor: lineup.primaryColor))
                          ],
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerCardBadge extends StatelessWidget {
  const _PlayerCardBadge(
      {required this.player, required this.lang, required this.borderColor});
  final LineupPlayer player;
  final AppLanguage lang;
  final Color borderColor;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            PlayerAvatar(
                playerId: player.id,
                name: player.en,
                number: player.number,
                jerseyColor: borderColor,
                size: 48),
            Positioned(
              top: -4,
              right: -6,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white, width: 1.2)),
                child: Text('${player.number}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3), blurRadius: 4)
              ]),
          child: Text(player.nameFor(lang),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w900)),
        ),
      ],
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.emerald),
          const SizedBox(width: 10),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _PitchMarkingsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.white.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawLine(
        Offset(0, size.height / 2), Offset(size.width, size.height / 2), p);
    canvas.drawCircle(Offset(size.width / 2, size.height / 2), 46, p);
    canvas.drawRect(
        Rect.fromCenter(
            center: Offset(size.width / 2, 34),
            width: size.width * 0.52,
            height: 68),
        p);
    canvas.drawRect(
        Rect.fromCenter(
            center: Offset(size.width / 2, size.height - 34),
            width: size.width * 0.52,
            height: 68),
        p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
