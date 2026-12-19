import 'player_profile.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/translator.dart';
import '../providers/locale_provider.dart';
import '../data/squad.dart';
import '../widgets/player_avatar.dart';
import '../widgets/team_crest.dart';

class SquadScreen extends StatefulWidget {
  const SquadScreen({super.key, this.team = 'Newroz'});
  final String team;
  @override
  State<SquadScreen> createState() => _SquadState();
}

class _SquadState extends State<SquadScreen> {
  late String team = SquadData.canonical(widget.team);
  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleProvider>().language;
    final index = lang == AppLanguage.english
        ? 0
        : lang == AppLanguage.kurdish
            ? 1
            : 2;
    final roles = const [
      ['Head coach', 'Goalkeepers', 'Defenders', 'Midfielders', 'Forwards'],
      [
        'ڕاهێنەر',
        'گۆڵپارێزەکان',
        'بەرگریکارەکان',
        'ناوەڕاستەکان',
        'هێرشبەرەکان'
      ],
      ['المدرب', 'حراس المرمى', 'المدافعون', 'لاعبو الوسط', 'المهاجمون']
    ][index];
    final members = SquadData.rosters[team]!;
    String name(Member p) => index == 0 ? p.name : p.ar;
    Widget photo(Member p, double size) => PlayerAvatar(
        name: p.name,
        number: p.number,
        playerId: p.id,
        jerseyColor: const Color(0xff26374a),
        size: size);
    return Scaffold(
        appBar: AppBar(
            title: Text(['Squad', 'تیمی یاریزانان', 'قائمة الفريق'][index])),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(children: [
                  Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                      child: DropdownButtonFormField<String>(
                          initialValue: team,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              border: OutlineInputBorder()),
                          items: [
                            for (final t in SquadData.rosters.keys)
                              DropdownMenuItem(
                                  value: t,
                                  child: Row(children: [
                                    TeamCrest(name: t, size: 34),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Text(Tr.text(lang, t),
                                            overflow: TextOverflow.ellipsis))
                                  ]))
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => team = v);
                          })),
                  Expanded(
                      child: ListView(
                          key: ValueKey(team),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                          children: [
                        for (var role = 0; role < 5; role++) ...[
                          Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(roles[role],
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontWeight: FontWeight.w800))),
                          for (final p in members.where((p) => p.role == role))
                            Card(
                                key: ValueKey(p.id),
                                margin: const EdgeInsets.only(bottom: 6),
                                child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    leading: photo(p, 54),
                                    title: Text(name(p),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    trailing: p.number > 0
                                        ? Text('#${p.number}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium)
                                        : null,
                                    onTap: () => showModalBottomSheet<void>(
                                        context: context,
                                        showDragHandle: true,
                                        builder: (_) => SafeArea(
                                            child: SingleChildScrollView(
                                                padding: const EdgeInsets.only(
                                                    bottom: 28),
                                                child: Center(
                                                    child: Column(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: [
                                                      photo(p, 168),
 PlayerFacts(id:p.id),
                                                      const SizedBox(
                                                          height: 14),
                                                      Text(name(p),
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: Theme.of(
                                                                  context)
                                                              .textTheme
                                                              .headlineSmall),
                                                      Text(index == 0
                                                          ? p.ar
                                                          : p.name),
                                                      const SizedBox(
                                                          height: 16),
                                                      TeamCrest(
                                                          name: team, size: 42),
                                                      Text(Tr.text(lang, team))
                                                    ])))))))
                        ]
                      ]))
                ]))));
  }
}
