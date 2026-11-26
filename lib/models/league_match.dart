/// One Iraq Stars League fixture.
class LeagueMatch {
  const LeagueMatch({
    required this.home,
    required this.away,
    required this.kickoff,
    this.timeConfirmed = true,
  });

  /// Our club, as spelled in the fixtures list.
  static const String newroz = 'Newroz';

  final String home;
  final String away;

  /// When [timeConfirmed] is false only the date is meaningful.
  final DateTime kickoff;
  final bool timeConfirmed;

  bool get involvesNewroz => home == newroz || away == newroz;
  bool get isNewrozHome => home == newroz;

  /// Kickoff date without the time of day.
  DateTime get day => DateTime(kickoff.year, kickoff.month, kickoff.day);

  /// Stable id that ties tickets to this match, e.g. `20261121_newroz_al-karma`.
  String get id {
    final month = kickoff.month.toString().padLeft(2, '0');
    final dayOfMonth = kickoff.day.toString().padLeft(2, '0');
    return '${kickoff.year}$month${dayOfMonth}_${_slug(home)}_${_slug(away)}';
  }

  /// Tickets are sold only for Newroz home matches that have not started.
  bool get canBookTickets => isNewrozHome && kickoff.isAfter(DateTime.now());

  static String _slug(String value) =>
      value.trim().toLowerCase().replaceAll(RegExp(r'[\s/\\|]+'), '-');
}
