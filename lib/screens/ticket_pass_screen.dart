import 'package:flutter/material.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../core/translator.dart';
import '../models/league_match.dart';
import '../providers/locale_provider.dart';
import '../widgets/team_crest.dart';
import 'home_screen.dart';

class TicketPassScreen extends StatelessWidget {
  const TicketPassScreen({
    super.key,
    required this.match,
    required this.sectionName,
    required this.seatNumbers,
    required this.holderName,
    required this.holderPhone,
    required this.totalPrice,
    required this.paymentMethod,
    required this.bookingCode,
  });

  final LeagueMatch match;
  final String sectionName;
  final List<int> seatNumbers;
  final String holderName;
  final String holderPhone;
  final int totalPrice;
  final String paymentMethod;
  final String bookingCode;

  String _tr(AppLanguage lang, String en, String ku, String ar) {
    if (lang == AppLanguage.kurdish) return ku;
    if (lang == AppLanguage.arabic) return ar;
    return en;
  }

  String _paymentLabel(AppLanguage lang) {
    if (paymentMethod == 'cash') {
      return _tr(
        lang,
        'Pay Cash at Gate',
        '\u067E\u0627\u0631\u06D5\u062F\u0627\u0646\u06CC \u06A9\u0627\u0634 \u0644\u06D5 \u062F\u06D5\u0631\u06AF\u0627',
        '\u0627\u0644\u062F\u0641\u0639 \u0646\u0642\u062F\u0627\u064B \u0639\u0646\u062F \u0627\u0644\u0628\u0648\u0627\u0628\u0629',
      );
    }
    return '${_tr(lang, 'Paid via', '\u062F\u0631\u0627\u0648\u06D5 \u0628\u06D5', '\u0645\u062F\u0641\u0648\u0639 \u0639\u0628\u0631')} ${paymentMethod.toUpperCase()}';
  }

  void _goHome(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (ctx) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    final qrPayload = 'NZ:$bookingCode';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          _tr(
            lang,
            'Your Match Ticket',
            '\u0628\u0644\u06CC\u062A\u06CC \u06CC\u0627\u0631\u06CC\u06CC\u06D5\u06A9\u06D5\u062A',
            '\u062A\u0630\u0643\u0631\u0629 \u0627\u0644\u0645\u0628\u0627\u0631\u0627\u0629',
          ),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.green.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.green),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.green,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _tr(
                                lang,
                                'Ticket Purchased Successfully!',
                                '\u0628\u0644\u06CC\u062A\u06D5\u06A9\u06D5\u062A \u0628\u06D5 \u0633\u06D5\u0631\u06A9\u06D5\u0648\u062A\u0648\u0648\u06CC\u06CC \u06A9\u0695\u062F\u0631\u0627!',
                                '\u062A\u0645 \u0634\u0631\u0627\u0621 \u0627\u0644\u062A\u0630\u0643\u0631\u0629 \u0628\u0646\u062C\u0627\u062D!',
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.w900,
                                color: AppColors.green,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _tr(
                                lang,
                                'Show this QR code at Newroz Stadium gate for entry.',
                                '\u0626\u06D5\u0645 \u06A9\u06C6\u062F\u06CC QR \u0644\u06D5 \u062F\u06D5\u0631\u06AF\u0627\u06CC \u06CC\u0627\u0631\u06CC\u06AF\u0627\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632 \u067E\u06CC\u0634\u0627\u0646 \u0628\u062F\u06D5 \u0628\u06C6 \u0686\u0648\u0648\u0646\u06D5 \u0698\u0648\u0648\u0631\u06D5\u0648\u06D5.',
                                '\u0623\u0638\u0647\u0631 \u0631\u0645\u0632 QR \u0647\u0630\u0627 \u0639\u0646\u062F \u0628\u0648\u0627\u0628\u0629 \u0645\u0644\u0639\u0628 \u0646\u0648\u0631\u0648\u0632 \u0644\u0644\u062F\u062E\u0648\u0644.',
                              ),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  elevation: 0,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: const BorderSide(
                      color: AppColors.emerald,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF8B0018), Color(0xFFC8102E)],
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              _tr(
                                lang,
                                'NEWROZ STADIUM • OFFICIAL E-TICKET',
                                '\u06CC\u0627\u0631\u06CC\u06AF\u0627\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632 • \u0628\u0644\u06CC\u062A\u06CC \u0641\u06D5\u0631\u0645\u06CC',
                                '\u0645\u0644\u0639\u0628 \u0646\u0648\u0631\u0648\u0632 • \u062A\u0630\u0643\u0631\u0629 \u0631\u0633\u0645\u064A\u0629',
                              ),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    children: [
                                      TeamCrest(name: match.home, size: 46),
                                      const SizedBox(height: 6),
                                      Text(
                                        Tr.text(lang, match.home),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 8),
                                  child: Text(
                                    'VS',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Column(
                                    children: [
                                      TeamCrest(name: match.away, size: 46),
                                      const SizedBox(height: 6),
                                      Text(
                                        Tr.text(lang, match.away),
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${Tr.text(lang, DateFormat('EEE, d MMM y • HH:mm').format(match.kickoff))} • ${Tr.text(lang, AppConstants.venue)}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: theme.colorScheme.outlineVariant,
                                ),
                              ),
                              child: QrImageView(
                                data: qrPayload,
                                version: QrVersions.auto,
                                size: 185,
                                backgroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                bookingCode,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  letterSpacing: 1.5,
                                  color: AppColors.emerald,
                                ),
                              ),
                            ),
                            const Divider(height: 24),
                            _PassRow(
                              _tr(
                                lang,
                                'Holder',
                                '\u062E\u0627\u0648\u06D5\u0646\u06CC \u0628\u0644\u06CC\u062A',
                                '\u062D\u0627\u0645\u0644 \u0627\u0644\u062A\u0630\u0643\u0631\u0629',
                              ),
                              holderName,
                            ),
                            _PassRow(
                              _tr(
                                lang,
                                'Section',
                                '\u0628\u06D5\u0634',
                                '\u0627\u0644\u0642\u0633\u0645',
                              ),
                              Tr.text(lang, sectionName),
                            ),
                            _PassRow(
                              _tr(
                                lang,
                                'Seats',
                                '\u06A9\u0648\u0631\u0633\u06CC\u06CC\u06D5\u06A9\u0627\u0646',
                                '\u0627\u0644\u0645\u0642\u0627\u0639\u062F',
                              ),
                              seatNumbers.join(', '),
                            ),
                            _PassRow(
                              _tr(
                                lang,
                                'Payment',
                                '\u067E\u0627\u0631\u06D5\u062F\u0627\u0646',
                                '\u0627\u0644\u062F\u0641\u0639',
                              ),
                              _paymentLabel(lang),
                            ),
                            _PassRow(
                              _tr(
                                lang,
                                'Total',
                                '\u06A9\u06C6\u06CC \u06AF\u0634\u062A\u06CC',
                                '\u0627\u0644\u0645\u062C\u0645\u0648\u0639',
                              ),
                              Tr.text(lang, Formatters.currency(totalPrice)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  onPressed: () => _goHome(context),
                  icon: const Icon(Icons.home_rounded),
                  label: Text(
                    _tr(
                      lang,
                      'Return to Home Screen',
                      '\u06AF\u06D5\u0695\u0627\u0646\u06D5\u0648\u06D5 \u0628\u06C6 \u0634\u0627\u0634\u06D5\u06CC \u0633\u06D5\u0631\u06D5\u06A9\u06CC',
                      '\u0627\u0644\u0639\u0648\u062F\u0629 \u0625\u0644\u0649 \u0627\u0644\u0634\u0627\u0634\u0629 \u0627\u0644\u0631\u0626\u064A\u0633\u064A\u0629',
                    ),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PassRow extends StatelessWidget {
  const _PassRow(this.label, this.value);
  final String label;
  final String value;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
