import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    final isOfficial = match.kickoff.difference(DateTime.now()).inMinutes <= 10;

    final homeLineup = TeamLineupsData.forTeam(match.home);
    final awayLineup = TeamLineupsData.forTeam(match.away);
    final activeLineup = _selectedTeam == 0 ? homeLineup : awayLineup;
    final activeTeamName = _selectedTeam == 0 ? match.home : match.away;

    return Scaffold(
      appBar: AppBar(
        title: Text(_tr(lang, 'Official Line-Up & Pitch', '\u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5\u06CC \u06CC\u0627\u0631\u06CC \u0648 \u06CC\u0627\u0631\u06CC\u06AF\u0627', '\u0627\u0644\u062A\u0634\u0643\u064A\u0644\u0629 \u0627\u0644\u0631\u0633\u0645\u064A\u0629 \u0648\u0627\u0644\u0645\u0644\u0639\u0628')),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: theme.colorScheme.outlineVariant)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(children: [
                          TeamCrest(name: Tr.text(lang, match.home), size: 50),
                          const SizedBox(height: 6),
                          Text(Tr.text(lang, match.home), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(homeLineup.formation, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: homeLineup.primaryColor)),
                        ]),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Column(children: [
                          Text(
                            score ?? (match.timeConfirmed ? DateFormat('HH:mm').format(match.kickoff) : Tr.text(lang, 'TBC')),
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: score != null ? AppColors.emerald : null),
                          ),
                          Text(Tr.text(lang, DateFormat('EEE, d MMM').format(match.kickoff)), style: theme.textTheme.bodySmall),
                        ]),
                      ),
                      Expanded(
                        child: Column(children: [
                          TeamCrest(name: Tr.text(lang, match.away), size: 50),
                          const SizedBox(height: 6),
                          Text(Tr.text(lang, match.away), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(awayLineup.formation, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: awayLineup.primaryColor)),
                        ]),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                segments: [
                  ButtonSegment(value: 0, label: Text(Tr.text(lang, match.home)), icon: const Icon(Icons.shield)),
                  ButtonSegment(value: 1, label: Text(Tr.text(lang, match.away)), icon: const Icon(Icons.sports_soccer)),
                ],
                selected: {_selectedTeam},
                onSelectionChanged: (s) => setState(() => _selectedTeam = s.first),
              ),
              const SizedBox(height: 12),
              _LineupGraphicBoard(
                teamName: Tr.text(lang, activeTeamName).toUpperCase(),
                lineup: activeLineup,
                lang: lang,
                isOfficial: isOfficial,
                formationText: _tr(lang, '${activeLineup.formation} FORMATION', '\u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5\u06CC ${activeLineup.formation}', '\u062A\u0634\u0643\u064A\u0644\u0629 ${activeLineup.formation}'),
                badgeLabel: isOfficial
                    ? _tr(lang, 'OFFICIAL LINE-UP', '\u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5\u06CC \u0641\u06D5\u0631\u0645\u06CC', '\u0627\u0644\u062A\u0634\u0643\u064A\u0644\u0629 \u0627\u0644\u0631\u0633\u0645\u064A\u0629')
                    : _tr(lang, '10 MIN BEFORE KICK-OFF', '\u0661\u0660 \u062E\u0648\u0644\u06D5\u06A9 \u067E\u06CE\u0634 \u06CC\u0627\u0631\u06CC', '\u0642\u0628\u0644 \u0661\u0660 \u062F\u0642\u0627\u0626\u0642'),
              ),
              const SizedBox(height: 16),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: theme.colorScheme.outlineVariant)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_tr(lang, 'Match Details', '\u0632\u0627\u0646\u06CC\u0627\u0631\u06CC \u06CC\u0627\u0631\u06CC', '\u062A\u0641\u0627\u0635\u064A\u0644 \u0627\u0644\u0645\u0628\u0627\u0631\u0627\u0629'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const Divider(height: 20),
                      _DetailLine(Icons.stadium_outlined, _tr(lang, 'Stadium', '\u06CC\u0627\u0631\u06CC\u06AF\u0627', '\u0627\u0644\u0645\u0644\u0639\u0628'), match.isNewrozHome ? Tr.text(lang, AppConstants.venue) : Tr.text(lang, match.home)),
                      _DetailLine(Icons.groups_outlined, _tr(lang, 'Capacity', '\u062C\u06CE\u06AF\u0627\u06CC \u0647\u0627\u0646\u062F\u06D5\u0631\u0627\u0646', '\u0633\u0639\u0629 \u0627\u0644\u0645\u0644\u0639\u0628'), '14,500'),
                      _DetailLine(Icons.sports, _tr(lang, 'Coach', '\u0695\u0627\u0647\u06CE\u0646\u06D5\u0631', '\u0627\u0644\u0645\u062F\u0631\u0628'), SquadData.coach ?? 'Newroz SC Staff'),
                      _DetailLine(Icons.timer_outlined, _tr(lang, 'Lineup Lock', '\u06A9\u0627\u062A\u06CC \u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5', '\u0645\u0648\u0639\u062F \u0627\u0644\u062A\u0634\u0643\u064A\u0644\u0629'), _tr(lang, '10 mins before match', '\u0661\u0660 \u062E\u0648\u0644\u06D5\u06A9 \u067E\u06CE\u0634 \u06CC\u0627\u0631\u06CC', '\u0642\u0628\u0644 \u0661\u0660 \u062F\u0642\u0627\u0626\u0642')),
                    ],
                  ),
                ),
              ),
              if (match.isNewrozHome) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StadiumScreen(match: match))),
                  icon: const Icon(Icons.event_seat),
                  label: Text(AppStrings.of(lang, 'book_tickets')),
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
    required this.teamName,
    required this.lineup,
    required this.lang,
    required this.isOfficial,
    required this.formationText,
    required this.badgeLabel,
  });

  final String teamName;
  final TeamLineup lineup;
  final AppLanguage lang;
  final bool isOfficial;
  final String formationText;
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
          colors: [lineup.accentColor, const Color(0xFF0A1128), lineup.primaryColor],
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 18, offset: const Offset(0, 8)),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(

children: [
TeamCrest(name: teamName, size: 36),
const SizedBox(width: 10),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(teamName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
Text(formationText, style: const TextStyle(color: Color(0xFFFACC15), fontWeight: FontWeight.w800, fontSize: 11)),
],
),
),
Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
decoration: BoxDecoration(
color: isOfficial ? const Color(0xFF16A34A) : const Color(0xFFFACC15),
borderRadius: BorderRadius.circular(10),
),
child: Text(
badgeLabel,
style: TextStyle(color: isOfficial ? Colors.white : Colors.black, fontWeight: FontWeight.w900, fontSize: 10),
),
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
colors: [Color(0xFF14532D), Color(0xFF166534), Color(0xFF15803D), Color(0xFF14532D)],
),
border: Border.all(color: Colors.white70, width: 2),
),
child: Stack(
children: [
Positioned.fill(child: CustomPaint(painter: _PitchMarkingsPainter())),
Padding(
padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
child: Column(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
for (final row in rows)
Row(
mainAxisAlignment: MainAxisAlignment.spaceEvenly,
children: [
for (final player in row) _PlayerCardBadge(player: player, lang: lang, borderColor: lineup.primaryColor),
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
const _PlayerCardBadge({required this.player, required this.lang, required this.borderColor});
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
Container(
width: 44,
height: 44,
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: LinearGradient(
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
colors: [Colors.white, borderColor.withValues(alpha: 0.25)],
),
border: Border.all(color: Colors.white, width: 2),
boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 6)],
),
child: Icon(Icons.person, color: borderColor, size: 30),
),
Positioned(
top: -4,
right: -6,
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
decoration: BoxDecoration(
color: borderColor,
borderRadius: BorderRadius.circular(8),
border: Border.all(color: Colors.white, width: 1.2),
),
child: Text('${player.number}', style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w900)),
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
boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.3), blurRadius: 4)],
),
child: Text(
player.nameFor(lang),
maxLines: 1,
overflow: TextOverflow.ellipsis,
style: const TextStyle(color: Color(0xFF0F172A), fontSize: 9.5, fontWeight: FontWeight.w900),
),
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
canvas.drawLine(Offset(0, size.height / 2), Offset(size.width, size.height / 2), p);
canvas.drawCircle(Offset(size.width / 2, size.height / 2), 46, p);
canvas.drawRect(Rect.fromCenter(center: Offset(size.width / 2, 34), width: size.width * 0.52, height: 68), p);
canvas.drawRect(Rect.fromCenter(center: Offset(size.width / 2, size.height - 34), width: size.width * 0.52, height: 68), p);
}
@override
bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
