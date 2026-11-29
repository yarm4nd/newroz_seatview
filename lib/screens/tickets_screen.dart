import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../core/translator.dart';
import '../models/league_match.dart';
import '../providers/booking_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/team_crest.dart';
import 'ticket_pass_screen.dart';

class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  String _tr(AppLanguage lang, String en, String ku, String ar) {
    if (lang == AppLanguage.kurdish) return ku;
    if (lang == AppLanguage.arabic) return ar;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    final tickets = context.watch<BookingProvider>().tickets;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(lang, 'my_tickets'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: tickets.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.confirmation_number_outlined, size: 64, color: AppColors.emerald),
                      const SizedBox(height: 12),
                      Text(
                        _tr(lang, 'No tickets purchased yet', '\u0647\u06CE\u0634\u062A\u0627 \u0647\u06CC\u0686 \u0628\u0644\u06CC\u062A\u06CE\u06A9\u062A \u0646\u06D5\u06A9\u0695\u06CC\u0648\u06D5', '\u0644\u0645 \u062A\u0634\u062A\u0631\u0650 \u0623\u064A \u062A\u0630\u0643\u0631\u0629 \u0628\u0639\u062F'),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tickets.length,
                  itemBuilder: (context, index) {
                    final t = tickets.elementAt(index);
                    final teams = t.matchTitle.split(' vs ');
                    final home = teams.isNotEmpty ? teams.elementAt(0) : 'Newroz';
                    final away = teams.length > 1 ? teams.elementAt(1) : 'Opponent';
                    final m = LeagueMatch(home: home, away: away, kickoff: t.kickoff, timeConfirmed: true);

                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                        side: const BorderSide(color: AppColors.emerald, width: 1.4),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (ctx) => TicketPassScreen(
                              match: m,
                              sectionName: t.section.name,
                              seatNumbers: [t.seatNumber],
                              holderName: t.holderName,
                              holderPhone: t.phone,
                              totalPrice: t.price,
                              paymentMethod: 'cash',
                              bookingCode: t.code,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  TeamCrest(name: home, size: 36),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${Tr.text(lang, home)} vs ${Tr.text(lang, away)}',
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                                    ),
                                  ),
                                  const Icon(Icons.qr_code_2, color: AppColors.emerald, size: 28),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                '${Tr.text(lang, DateFormat('EEE, d MMM y • HH:mm').format(t.kickoff))} • ${Tr.text(lang, t.section.name)}',
                                style: theme.textTheme.bodySmall,
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.emerald.withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      '${_tr(lang, 'Seat', '\u06A9\u0648\u0631\u0633\u06CC', '\u0627\u0644\u0645\u0642\u0639\u062F')}: ${t.seatNumber}',
                                      style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w800, fontSize: 12),
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    Tr.text(lang, Formatters.currency(t.price)),
                                    style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.emerald),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _tr(lang, 'Tap to open QR code pass →', '\u06A9\u0644\u06CC\u06A9 \u0628\u06A9\u06D5 \u0628\u06C6 \u0628\u06CC\u0646\u06CC\u0646\u06CC \u06A9\u06C6\u062F\u06CC QR ←', '\u0627\u0636\u063A\u0637 \u0644\u0639\u0631\u0636 \u0631\u0645\u0632 QR ←'),
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.emerald),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
