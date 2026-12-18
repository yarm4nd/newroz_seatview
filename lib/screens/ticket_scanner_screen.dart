import '../core/update_text.dart';
import 'package:flutter/foundation.dart';

import '../providers/admin_provider.dart';
import '../services/live.dart';
import '../widgets/analytics.dart';

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/ticket.dart';
import '../providers/booking_provider.dart';
import '../services/database_service.dart';
import 'ticket_qr_screen.dart';

enum _Outcome { valid, alreadyUsed, invalid }

class _ScanResult {
  const _ScanResult(this.outcome, {this.ticket, this.usedAt});

  final _Outcome outcome;
  final Ticket? ticket;
  final DateTime? usedAt;
}

/// Gate check: scans a ticket QR code, accepts it once, rejects it afterwards.
class TicketScannerScreen extends StatefulWidget {
  const TicketScannerScreen({super.key});

  @override
  State<TicketScannerScreen> createState() => _TicketScannerScreenState();
}

class _TicketScannerScreenState extends State<TicketScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
  );
  final TextEditingController _manualController = TextEditingController();

  _ScanResult? _result;
  String? match;
  bool _checking = false;

  @override
  void dispose() {
    _controller.dispose();
    _manualController.dispose();
    super.dispose();
  }

  Future<void> _check(String raw) async {
    if (_checking || _result != null) return;
    if (match == null) return;
    setState(() => _checking = true);
    try {
      final tickets = context.read<BookingProvider>().tickets;
      var code = raw.trim();
      if (code.startsWith(TicketQr.prefix)) {
        code = code.substring(TicketQr.prefix.length);
      }

      if (code.startsWith('NEWROZ-TICKET|')) code = code.split('|')[1];
      Ticket? found;
      DateTime? usedAt;
      if (Live.enabled) {
        final r = await Live.call('scan', {'match': match, 'code': code});
        if (r['ticket'] != null) found = Ticket.fromMap(r['ticket']);
        if (r['used'] != null)
          usedAt = DateTime.fromMillisecondsSinceEpoch(r['used']);
      } else
        for (final ticket in tickets) {
          if (ticket.matchId == match && ticket.code == code) {
            found = ticket;
            break;
          }
        }

      _ScanResult result;
      if (found == null) {
        result = const _ScanResult(_Outcome.invalid);
      } else {
        if (!Live.enabled)
          usedAt = await DatabaseService.instance.checkIn(found.code);
        result = usedAt == null
            ? _ScanResult(_Outcome.valid, ticket: found)
            : _ScanResult(_Outcome.alreadyUsed, ticket: found, usedAt: usedAt);
      }

      if (!mounted) return;
      setState(() => _result = result);
    } catch (_) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: UpdateText('Entry unconfirmed. Check staff key and connection.'),
          ),
        );
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _reset() {
    _manualController.clear();
    setState(() => _result = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = _result;
    final games = {
      for (final m in context.read<AdminProvider>().matches.where(
        (m) => m.isNewrozHome,
      ))
        m.id: '${m.home} v ${m.away} · ${m.day.toString().split(" ").first}',
      for (final t in context.read<BookingProvider>().tickets)
        t.matchId: t.matchId,
    };

    return Scaffold(
      appBar: AppBar(title: const UpdateText('Scan ticket')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButton<String>(
                isExpanded: true,
                hint: const UpdateText('Select gate match'),
                value: match,
                items: [
                  for (final e in games.entries)
                    DropdownMenuItem(
                      value: e.key,
                      child: UpdateText(e.value, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: _checking
                    ? null
                    : (v) => setState(() {
                        match = v;
                        _result = null;
                      }),
              ),
              if (Live.enabled) const StaffKey(),
              if (_checking) const LinearProgressIndicator(),
              if (match != null &&
                  (kIsWeb ||
                      defaultTargetPlatform == TargetPlatform.android ||
                      defaultTargetPlatform == TargetPlatform.iOS ||
                      defaultTargetPlatform == TargetPlatform.macOS))
                SizedBox(
                  height: 280,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: MobileScanner(
                      controller: _controller,
                      onDetect: (capture) {
                        if (capture.barcodes.isEmpty) return;
                        final raw = capture.barcodes.first.rawValue;
                        if (raw != null) _check(raw);
                      },
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              if (result != null)
                _ResultCard(result: result, onNext: _reset)
              else ...[
                UpdateText(
                  'Point the camera at the ticket QR code, or type the code:',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _manualController,
                        textInputAction: TextInputAction.done,
                        onSubmitted: _check,
                        decoration: InputDecoration(
                          hintText: local(context,'Ticket code'),
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: local(context,'Check'),
                      onPressed: () => _check(_manualController.text),
                      icon: const Icon(Icons.check),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result, required this.onNext});

  final _ScanResult result;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ticket = result.ticket;

    final (Color color, IconData icon, String title) = switch (result.outcome) {
      _Outcome.valid => (AppColors.green, Icons.check_circle, 'VALID TICKET'),
      _Outcome.alreadyUsed => (AppColors.red, Icons.error, 'ALREADY USED'),
      _Outcome.invalid => (AppColors.red, Icons.cancel, 'INVALID TICKET'),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: UpdateText(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (ticket != null) ...[
            const SizedBox(height: 12),
            UpdateText(
              ticket.matchTitle,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            UpdateText(Formatters.dateTime(ticket.kickoff)),
            const SizedBox(height: 4),
            UpdateText(
              '${ticket.section.name} • Row ${ticket.row} • Seat ${ticket.seatNumber}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(ticket.holderName),
            Text(ticket.code),
          ],
          if (result.usedAt != null) ...[
            const SizedBox(height: 4),
            UpdateText('First used: ${Formatters.dateTime(result.usedAt!)}'),
          ],
          if (result.outcome == _Outcome.invalid) ...[
            const SizedBox(height: 8),
            const UpdateText('Ticket invalid for this match.'),
          ],
          const SizedBox(height: 16),
          FilledButton(onPressed: onNext, child: const UpdateText('Scan next')),
        ],
      ),
    );
  }
}
