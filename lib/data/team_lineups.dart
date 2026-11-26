import 'package:flutter/material.dart';
import '../providers/locale_provider.dart';

class LineupPlayer {
  const LineupPlayer({
    required this.number,
    required this.en,
    required this.ku,
    required this.ar,
    required this.jerseyColor,
  });

  final int number;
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
    final spec = _rosters[teamName.trim()] ?? _defaultSpec;
    final players = <LineupPlayer>[];
    for (var i = 0; i < 11; i++) {
      final parts = spec.entries.elementAt(i).split('|');
      players.add(
        LineupPlayer(
          number: int.parse(parts.elementAt(0)),
          en: parts.elementAt(1),
          ku: parts.elementAt(2),
          ar: parts.elementAt(3),
          jerseyColor: spec.primary,
        ),
      );
    }
    return TeamLineup(
      formation: spec.formation,
      primaryColor: spec.primary,
      accentColor: spec.accent,
      players: players,
    );
  }

  static const _TeamSpec _defaultSpec = _TeamSpec('4-2-3-1', Color(0xFF1E3A8A), Color(0xFF3B82F6), [
    '1|MUSTAFA|\u0645\u0633\u062A\u06D5\u0641\u0627|\u0645\u0635\u0637\u0641\u0649',
    '2|HASSAN|\u062D\u06D5\u0633\u06D5\u0646|\u062D\u0633\u0646',
    '4|ZAID|\u0632\u06D5\u06CC\u062F|\u0632\u064A\u062F',
    '5|KARAR|\u06A9\u06D5\u0631\u0627\u0631|\u0643\u0631\u0627\u0631',
    '3|SAJJAD|\u0633\u06D5\u062C\u0627\u062F|\u0633\u062C\u0627\u062F',
    '6|AMJAD|\u0626\u06D5\u0645\u062C\u06D5\u062F|\u0623\u0645\u062C\u062F',
    '8|HAIDAR|\u062D\u06D5\u06CC\u062F\u06D5\u0631|\u062D\u064A\u062F\u0631',
    '10|ALI|\u0639\u06D5\u0644\u06CC|\u0639\u0644\u064A',
    '7|MUNTADHER|\u0645\u0648\u0646\u062A\u06D5\u0632\u06D5\u0631|\u0645\u0646\u062A\u0638\u0631',
    '11|YOUSIF|\u06CC\u0648\u0648\u0633\u0641|\u064A\u0648\u0633\u0641',
    '9|MOHANAD|\u0645\u0648\u0647\u06D5\u0646\u06D5\u062F|\u0645\u0647\u0646\u062F',
  ]);

  static const Map<String, _TeamSpec> _rosters = {
    'Newroz': _TeamSpec('4-3-3', Color(0xFFC8102E), Color(0xFF8B0018), [
      '1|RAWA|\u0695\u06D5\u0648\u0627|\u0631\u0648\u0627',
      '2|DIYAR|\u062F\u06CC\u0627\u0631|\u062F\u064A\u0627\u0631',
      '4|RASTGO|\u0695\u0627\u0633\u062A\u06AF\u06C6|\u0631\u0627\u0633\u062A\u0643\u0648',
      '5|HAREM|\u0647\u06D5\u0631\u06CE\u0645|\u0647\u0631\u064A\u0645',
      '3|SHWAN|\u0634\u0648\u0627\u0646|\u0634\u0648\u0627\u0646',
      '6|ASO|\u0626\u0627\u0633\u06C6|\u0622\u0633\u0648',
      '8|IBRAHIM|\u0626\u06CC\u0628\u0631\u0627\u0647\u06CC\u0645|\u0625\u0628\u0631\u0627\u0647\u064A\u0645',
      '10|MARWAN|\u0645\u06D5\u0631\u0648\u0627\u0646|\u0645\u0631\u0648\u0627\u0646',
      '7|ROSTAM|\u0695\u06C6\u0633\u062A\u06D5\u0645|\u0631\u0633\u062A\u0645',
      '11|CLAUDIO|\u06A9\u0644\u0627\u0648\u062F\u06CC\u06C6|\u0643\u0644\u0627\u0648\u062F\u064A\u0648',
      '9|ALASSANE|\u0626\u06D5\u0644\u0627\u0633\u0627\u0646|\u0623\u0644\u0627\u0633\u0627\u0646',
    ]),
    'Shorta Baghdad': _TeamSpec('4-2-3-1', Color(0xFF15803D), Color(0xFF14532D), [
      '1|BASIL|\u0628\u0627\u0633\u0644|\u0628\u0627\u0633\u0644',
      '2|MANAF|\u0645\u06D5\u0646\u0627\u0641|\u0645\u0646\u0627\u0641',
      '4|AYOUB|\u0626\u06D5\u06CC\u0648\u0648\u0628|\u0623\u064A\u0648\u0628',
      '5|FAISAL|\u0641\u06D5\u06CC\u0633\u06D5\u06B5|\u0641\u064A\u0635\u0644',
      '3|YAHYA|\u06CC\u06D5\u062D\u06CC\u0627|\u064A\u062D\u064A\u0649',
      '6|RAZZAQ|\u0695\u06D5\u0632\u0627\u0642|\u0631\u0632\u0627\u0642',
      '8|BASSAM|\u0628\u06D5\u0633\u0627\u0645|\u0628\u0633\u0627\u0645',
      '10|MAWAS|\u0645\u06D5\u0648\u0627\u0633|\u0645\u0648\u0627\u0633',
      '7|LUCAS|\u0644\u06C6\u06A9\u0627\u0633|\u0644\u0648\u0643\u0627\u0633',
      '11|FAHAD|\u0641\u06D5\u0647\u06D5\u062F|\u0641\u0647\u062F',
      '9|MOHANAD|\u0645\u0648\u0647\u06D5\u0646\u06D5\u062F|\u0645\u0647\u0646\u062F',
    ]),
  };
}

class _TeamSpec {
  const _TeamSpec(this.formation, this.primary, this.accent, this.entries);
  final String formation;
  final Color primary;
  final Color accent;
  final List<String> entries;
}
