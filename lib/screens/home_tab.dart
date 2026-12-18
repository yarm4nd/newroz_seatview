import '../core/update_text.dart';
import 'club.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../core/translator.dart';
import '../models/league_match.dart';
import '../models/membership_tier.dart';
import '../providers/admin_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/membership_provider.dart';
import '../widgets/product_art.dart';
import '../widgets/team_crest.dart';
import 'match_detail_screen.dart';
import 'news_screen.dart';
import 'squad_screen.dart';
import 'stadium_screen.dart';
import 'ticket_stores_screen.dart';
import 'tickets_screen.dart';

String trHome(AppLanguage lang, String en, String ku, String ar) {
  if (lang == AppLanguage.kurdish) return ku;
  if (lang == AppLanguage.arabic) return ar;
  return en;
}

String whenHome(LeagueMatch match, AppLanguage lang) {
  final time = match.timeConfirmed
      ? DateFormat('HH:mm').format(match.kickoff)
      : Tr.text(lang, 'TBC');
  return '${Tr.text(lang, DateFormat('EEE, d MMM').format(match.kickoff))} • $time';
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key, required this.onNavigate});
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final tier = context.watch<MembershipProvider>().tierFor(auth.user?.id);
    final lang = context.watch<LocaleProvider>().language;
    final admin = context.watch<AdminProvider>();
    final ticketCount = context.watch<BookingProvider>().tickets.length;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final upcoming = admin.matches
        .where((m) => m.involvesNewroz && !m.day.isBefore(today))
        .toList();
    final next = games(admin)
        .where((m) => m.canBookTickets && admin.phase(m).isEmpty)
        .firstOrNull;
    final later = upcoming.take(4).toList();
    final firstName = (auth.user?.name ?? '').trim().split(' ').first;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            HomeHeader(name: firstName, tier: tier, lang: lang),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const ClubPanel(),
                      const SizedBox(height: 16),
                      Row(children: [
                        Expanded(
                            child: ActionTile(
                                icon: Icons.event_seat,
                                label: trHome(
                                    lang,
                                    'Book seats',
                                    '\u062D\u06CC\u062C\u0632\u06A9\u0631\u062F\u0646\u06CC \u06A9\u0648\u0631\u0633\u06CC',
                                    '\u062D\u062C\u0632 \u0645\u0642\u0627\u0639\u062F'),
                                onTap: () {
                                  if (next == null) {
                                    onNavigate(1);
                                    return;
                                  }
                                  Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                          builder: (ctx) =>
                                              StadiumScreen(match: next)));
                                })),
                        Expanded(
                            child: ActionTile(
                                icon: Icons.confirmation_number_outlined,
                                label: ticketCount > 0
                                    ? local(context,'Tickets ($ticketCount)')
                                    : trHome(
                                        lang,
                                        'My tickets',
                                        '\u0628\u0644\u06CC\u062A\u06D5\u06A9\u0627\u0646\u0645',
                                        '\u062A\u0630\u0627\u0643\u0631\u064A'),
                                onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                        builder: (ctx) =>
                                            const TicketsScreen())))),
                        Expanded(
                            child: ActionTile(
                                icon: Icons.groups_outlined,
                                label: trHome(
                                    lang,
                                    'Squad',
                                    '\u067E\u06CE\u06A9\u0647\u0627\u062A\u06D5',
                                    '\u0627\u0644\u0641\u0631\u064A\u0642'),
                                onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                        builder: (ctx) =>
                                            const SquadScreen())))),
                        Expanded(
                            child: ActionTile(
                                icon: Icons.newspaper,
                                label: trHome(
                                    lang,
                                    'News',
                                    '\u0647\u06D5\u0648\u0627\u06B5\u06D5\u06A9\u0627\u0646',
                                    '\u0627\u0644\u0623\u062E\u0628\u0627\u0631'),
                                onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                        builder: (ctx) =>
                                            const NewsScreen())))),
                      ]),
                      if (later.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        SectionHeader(
                            title: trHome(
                                lang,
                                'Newroz fixtures',
                                '\u06CC\u0627\u0631\u06CC\u06CC\u06D5\u06A9\u0627\u0646\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632',
                                '\u0645\u0628\u0627\u0631\u064A\u0627\u062A \u0646\u0648\u0631\u0648\u0632'),
                            action: trHome(
                                lang,
                                'See all',
                                '\u0647\u06D5\u0645\u0648\u0648\u06CC',
                                '\u0639\u0631\u0636 \u0627\u0644\u0643\u0644'),
                            onAction: () => onNavigate(1)),
                        for (final match in later)
                          FixtureTile(
                              match: match,
                              score: admin.scoreFor(match),
                              lang: lang),
                      ],
                      const SizedBox(height: 24),
                      SectionHeader(
                          title: trHome(
                              lang,
                              'Latest news',
                              '\u062F\u0648\u0627\u06CC\u06CC\u0646 \u0647\u06D5\u0648\u0627\u06B5',
                              '\u0622\u062E\u0631 \u0627\u0644\u0623\u062E\u0628\u0627\u0631'),
                          action: trHome(
                              lang,
                              'See all',
                              '\u0647\u06D5\u0645\u0648\u0648\u06CC',
                              '\u0639\u0631\u0636 \u0627\u0644\u0643\u0644'),
                          onAction: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                  builder: (ctx) => const NewsScreen()))),
                      for (final item in admin.news.take(2))
                        NewsCard(item: item),
                      const SizedBox(height: 24),
                      SectionHeader(
                          title: trHome(
                              lang,
                              'Team shop',
                              '\u0641\u0631\u06C6\u0634\u06AF\u0627\u06CC \u06CC\u0627\u0646\u06D5',
                              '\u0645\u062A\u062C\u0631 \u0627\u0644\u0646\u0627\u062F\u064A'),
                          action: trHome(
                              lang,
                              'Open shop',
                              '\u06A9\u0631\u062F\u0646\u06D5\u0648\u06D5\u06CC \u0641\u0631\u06C6\u0634\u06AF\u0627',
                              '\u0641\u062A\u062D \u0627\u0644\u0645\u062A\u062C\u0631'),
                          onAction: () => onNavigate(2)),
                      SizedBox(
                        height: 150,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: admin.products.length < 6
                              ? admin.products.length
                              : 6,
                          separatorBuilder: (ctx, i) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, index) {
                            final product = admin.products.elementAt(index);
                            return GestureDetector(
                              onTap: () => onNavigate(2),
                              child: SizedBox(
                                width: 120,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                          child: ProductArt(
                                              product: product, iconSize: 40)),
                                      const SizedBox(height: 6),
                                      Text(Tr.text(lang, product.name),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700)),
                                      Text(
                                          Tr.text(
                                              lang,
                                              Formatters.currency(
                                                  product.price)),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall),
                                    ]),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomeHeader extends StatelessWidget {
  const HomeHeader(
      {super.key, required this.name, required this.tier, required this.lang});
  final String name;
  final MembershipTier? tier;
  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 24, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [ink, Color(0xff075349)]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Row(children: [
        const TeamCrest(name: 'Newroz', size: 46),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
              trHome(
                  lang,
                  'Welcome back,',
                  '\u0628\u06D5\u062E\u06CE\u0631\u0628\u06CE\u06CC\u062A\u06D5\u0648\u06D5\u060C',
                  '\u0623\u0647\u0644\u0627\u064B \u0628\u0639\u0648\u062F\u062A\u0643\u060C'),
              style:
                  theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
          Text(name.isEmpty ? Tr.text(lang, AppConstants.appName) : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
              color: Colors.white24, borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.workspace_premium, size: 16, color: Colors.white),
            const SizedBox(width: 4),
            Text(
                tier != null
                    ? Tr.text(lang, tier!.label)
                    : trHome(
                        lang,
                        'Free fan',
                        '\u0647\u0627\u0646\u062F\u06D5\u0631',
                        '\u0645\u0634\u062C\u0639'),
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12)),
          ]),
        ),
      ]),
    );
  }
}

class NextMatchCard extends StatelessWidget {
  const NextMatchCard(
      {super.key,
      required this.match,
      required this.score,
      required this.lang});
  final LeagueMatch match;
  final String? score;
  final AppLanguage lang;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.colorScheme.outlineVariant)),
      child: InkWell(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => MatchDetailScreen(match: match))),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(
              children: [
                Text(
                    trHome(
                        lang,
                        'NEXT NEWROZ MATCH',
                        '\u06CC\u0627\u0631\u06CC \u062F\u0627\u0647\u0627\u062A\u0648\u0648\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632',
                        '\u0645\u0628\u0627\u0631\u0627\u0629 \u0646\u0648\u0631\u0648\u0632 \u0627\u0644\u0642\u0627\u062F\u0645\u0629'),
                    style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.emerald, fontWeight: FontWeight.w800)),
                const Spacer(),
                Text(
                    trHome(
                        lang,
                        'Pitch plan →',
                        '\u067E\u0644\u0627\u0646\u06CC \u06CC\u0627\u0631\u06CC\u06AF\u0627 ←',
                        '\u062E\u0637\u0629 \u0627\u0644\u0645\u0644\u0639\u0628 ←'),
                    style: const TextStyle(
                        color: AppColors.emerald,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: Column(children: [
                TeamCrest(name: match.home, size: 54),
                const SizedBox(height: 8),
                Text(Tr.text(lang, match.home),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700))
              ])),
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(score ?? 'VS',
                      style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: score != null
                              ? AppColors.emerald
                              : theme.colorScheme.outline))),
              Expanded(
                  child: Column(children: [
                TeamCrest(name: match.away, size: 54),
                const SizedBox(height: 8),
                Text(Tr.text(lang, match.away),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w700))
              ])),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              const Icon(Icons.calendar_today_outlined,
                  size: 18, color: AppColors.emerald),
              const SizedBox(width: 8),
              Expanded(child: Text(whenHome(match, lang)))
            ]),
            const SizedBox(height: 8),
            Row(children: [
              const Icon(Icons.location_on_outlined,
                  size: 18, color: AppColors.emerald),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(match.isNewrozHome
                      ? Tr.text(lang, AppConstants.venue)
                      : trHome(
                          lang,
                          'Away match',
                          '\u06CC\u0627\u0631\u06CC \u062F\u06D5\u0631\u06D5\u0648\u06D5',
                          '\u0645\u0628\u0627\u0631\u0627\u0629 \u062E\u0627\u0631\u062C \u0627\u0644\u0623\u0631\u0636')))
            ]),
            const SizedBox(height: 16),
            if (match.isNewrozHome) ...[
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => StadiumScreen(match: match))),
                icon: const Icon(Icons.event_seat),
                label: Text(trHome(
                    lang,
                    'Book tickets',
                    '\u06A9\u0695\u06CC\u0646\u06CC \u0628\u0644\u06CC\u062A',
                    '\u062D\u062C\u0632 \u0627\u0644\u062A\u0630\u0627\u0643\u0631')),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44)),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (ctx) => const TicketStoresScreen())),
                icon: const Icon(Icons.storefront_outlined, size: 18),
                label: Text(trHome(
                    lang,
                    'Buy physical tickets (Stores & Map)',
                    '\u06A9\u0695\u06CC\u0646\u06CC \u0628\u0644\u06CC\u062A\u06CC \u06A9\u0627\u063A\u06D5\u0632 (\u0641\u0631\u06C6\u0634\u06AF\u0627 \u0648 \u0646\u06D5\u062E\u0634\u06D5)',
                    '\u0634\u0631\u0627\u0621 \u062A\u0630\u0627\u0643\u0631 \u0648\u0631\u0642\u064A\u0629 (\u0627\u0644\u0645\u062A\u0627\u062C\u0631 \u0648\u0627\u0644\u062E\u0631\u064A\u0637\u0629)')),
              ),
            ],
          ]),
        ),
      ),
    );
  }
}

class ActionTile extends StatelessWidget {
  const ActionTile(
      {super.key,
      required this.icon,
      required this.label,
      required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(children: [
          Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: theme.colorScheme.primary)),
          const SizedBox(height: 6),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium),
        ]),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
      {super.key,
      required this.title,
      required this.action,
      required this.onAction});
  final String title;
  final String action;
  final VoidCallback onAction;
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800))),
        TextButton(onPressed: onAction, child: Text(action))
      ]));
}

class FixtureTile extends StatelessWidget {
  const FixtureTile(
      {super.key,
      required this.match,
      required this.score,
      required this.lang});
  final LeagueMatch match;
  final String? score;
  final AppLanguage lang;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final opponent = match.isNewrozHome ? match.away : match.home;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: theme.colorScheme.outlineVariant)),
      child: ListTile(
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (ctx) => MatchDetailScreen(match: match))),
        leading: TeamCrest(name: opponent, size: 40),
        title: Text(
            '${Tr.text(lang, match.home)} ${score ?? 'vs'} ${Tr.text(lang, match.away)}'),
        subtitle: Text(whenHome(match, lang)),
        trailing: Text(
            match.isNewrozHome
                ? trHome(lang, 'HOME', '\u06CC\u0627\u0631\u06CC\u06AF\u0627',
                    '\u0623\u0631\u0636\u0646\u0627')
                : trHome(lang, 'AWAY', '\u062F\u06D5\u0631\u06D5\u0648\u06D5',
                    '\u062E\u0627\u0631\u062C'),
            style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: match.isNewrozHome
                    ? AppColors.emerald
                    : theme.colorScheme.outline)),
      ),
    );
  }
}
