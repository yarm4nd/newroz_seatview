import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/translator.dart';
import '../models/league_match.dart';
import '../providers/admin_provider.dart';
import '../providers/locale_provider.dart';
import 'stadium_screen.dart';

/// Tickets tab of the Store: hero banner, then one card per home match.
class StoreTicketsTab extends StatelessWidget {
  const StoreTicketsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleProvider>().language;
    final cutoff = DateTime.now().subtract(const Duration(hours: 3));
    final matches = context
        .watch<AdminProvider>()
        .matches
        .where((m) => m.isNewrozHome && m.kickoff.isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.kickoff.compareTo(b.kickoff));

    if (matches.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(Tr.text(lang, 'No upcoming matches yet')),
        ),
      );
    }

    LeagueMatch? featured;
    for (final m in matches) {
      if (m.canBookTickets) {
        featured = m;
        break;
      }
    }

    final children = <Widget>[];
    if (featured != null) {
      children.add(
        _Hero(
          match: featured,
          onBuy: () => _openSeats(context, featured!),
        ),
      );
      children.add(const SizedBox(height: 16));
    }

    String? lastMonth;
    for (final match in matches) {
      final month = DateFormat('MMMM yyyy').format(match.kickoff).toUpperCase();
      if (month != lastMonth) {
        children.add(_MonthHeader(
            label: Tr.text(lang, DateFormat('MMMM yyyy').format(match.kickoff))
                .toUpperCase()));
        lastMonth = month;
      }
      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _MatchTicketCard(
            match: match,
            competition: _competitionOf(match),
            onBuy: () => _openSeats(context, match),
            onBuyVip: () => _openSeats(context, match, vipOnly: true),
          ),
        ),
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: children,
        ),
      ),
    );
  }

  void _openSeats(BuildContext context, LeagueMatch match,
      {bool vipOnly = false}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StadiumScreen(match: match, vipOnly: vipOnly),
      ),
    );
  }

  // Your LeagueMatch does not have a competition field yet, so this is fixed.
  // When you add one, return match.competition here instead.
  String _competitionOf(LeagueMatch match) => 'La Liga';
}

class _Hero extends StatelessWidget {
  const _Hero({required this.match, required this.onBuy});

  final LeagueMatch match;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 22),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(20)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0B1437), Color(0xFF1E2F6B)],
        ),
      ),
      child: Column(
        children: [
          Text(
            '${Tr.text(lang, match.home)} - ${Tr.text(lang, match.away)},\n${Tr.text(lang, 'tickets on sale!')}',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              color: const Color(0xFFFFC107),
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            Tr.text(lang, 'Secure your seat and enjoy the match at Newroz Stadium.'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: match.canBookTickets ? onBuy : null,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFD0102E),
                foregroundColor: Colors.white,
              ),
              child: Text(Tr.text(lang, 'Buy tickets').toUpperCase()),
            ),
          ),
        ],
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Text(
        label,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
            ),
      ),
    );
  }
}

class _MatchTicketCard extends StatelessWidget {
  const _MatchTicketCard({
    required this.match,
    required this.competition,
    required this.onBuy,
    required this.onBuyVip,
  });

  final LeagueMatch match;
  final String competition;
  final VoidCallback onBuy;
  final VoidCallback onBuyVip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lang = context.watch<LocaleProvider>().language;
    final date = Tr.text(lang, DateFormat('EEE d MMM').format(match.kickoff))
        .toUpperCase();
    final time = match.timeConfirmed
        ? DateFormat('HH:mm').format(match.kickoff)
        : Tr.text(lang, 'TBA');
    final canBuy = match.canBookTickets;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _Crest(name: match.home)),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    Text(Tr.text(lang, competition), style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      date,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${Tr.text(lang, 'KO:')} $time',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.fire,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(child: _Crest(name: match.away)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: canBuy ? onBuy : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFFC107),
                    foregroundColor: Colors.black,
                  ),
                  icon:
                      const Icon(Icons.confirmation_number_outlined, size: 18),
                  label: Text(Tr.text(lang, canBuy ? 'See tickets' : 'Not on sale')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: canBuy ? onBuyVip : null,
                  icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                  label: Text(Tr.text(lang, 'See VIP tickets')),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Team badge with initials, since no logo files are bundled yet.
class _Crest extends StatelessWidget {
  const _Crest({required this.name});

  final String name;

  String get _initials {
    if (name == LeagueMatch.newroz) return 'NZ';
    final words = name.split(' ').where((w) => w.isNotEmpty).toList();
    if (words.length >= 2) return (words[0][0] + words[1][0]).toUpperCase();
    return name.substring(0, name.length >= 2 ? 2 : name.length).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final color = name == LeagueMatch.newroz ? AppColors.fire : AppColors.ink;
    return Column(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: color,
          child: Text(
            _initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          Tr.text(context.watch<LocaleProvider>().language, name),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}
