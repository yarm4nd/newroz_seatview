import 'squad.dart';
import 'package:flutter/material.dart';
import '../providers/locale_provider.dart';

class LineupPlayer {
  const LineupPlayer({
    required this.number,
    required this.id,
    required this.en,
    required this.ku,
    required this.ar,
    required this.jerseyColor,
  });

  final int id, number;
  final String en;
  final String ku;
  final String ar;
  final Color jerseyColor;

  String nameFor(AppLanguage lang) {
    if (lang == AppLanguage.kurdish) return ku;
    if (lang == AppLanguage.arabic) return ar;
    return en;
  }
}

class TeamLineup {
  const TeamLineup({
    required this.formation,
    required this.primaryColor,
    required this.accentColor,
    required this.players,
  });

  final String formation;
  final Color primaryColor;
  final Color accentColor;
  final List<LineupPlayer> players;
}

class TeamLineupsData {
  const TeamLineupsData._();

  static TeamLineup forTeam(String teamName) {
    final team = SquadData.canonical(teamName);
    final all = SquadData.rosters[team] ?? const <Member>[];
    final primary =
        team == 'Newroz' ? const Color(0xffcb2127) : const Color(0xff16334b);
    final players = <LineupPlayer>[];
    for (final role in [1, 2, 3, 4]) {
      final options = all.where((p) => p.role == role).toList();
      options.sort((a, b) => priority(a).compareTo(priority(b)));
      for (final p in options.take([0, 1, 4, 3, 3][role])) {
        players.add(LineupPlayer(
            id: p.id,
            number: p.number,
            en: p.name,
            ku: p.ar,
            ar: p.ar,
            jerseyColor: primary));
      }
    }
    return TeamLineup(
        formation: '4-3-3',
        primaryColor: primary,
        accentColor: primary,
        players: players);
  }

  static int priority(Member p) => p.number > 0 ? p.number : 999;
}
