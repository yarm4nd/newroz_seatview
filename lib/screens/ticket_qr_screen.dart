import '../core/update_text.dart';
import '../services/live.dart';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/ticket.dart';
import '../services/database_service.dart';

/// What is written inside the QR code of a ticket.
class TicketQr {
  const TicketQr._();

  static const String prefix = 'NZ:';

  static String payload(Ticket ticket) => '$prefix${ticket.code}';
}

/// The ticket with its QR code, to show at the stadium gate.
class TicketQrScreen extends StatefulWidget {
  const TicketQrScreen({super.key, required this.ticket});

  final Ticket ticket;

  @override
  State<TicketQrScreen> createState() => _TicketQrScreenState();
}

class _TicketQrScreenState extends State<TicketQrScreen> {
  late Future<DateTime?> _usedAt;

  @override
  void initState() {
    super.initState();
    _usedAt = Live.enabled
        ? Live.used(widget.ticket.code)
        : DatabaseService.instance.getCheckIn(widget.ticket.code);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ticket = widget.ticket;
    final section = ticket.section;

    return Scaffold(
      appBar: AppBar(title: const UpdateText('Your ticket')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                elevation: 0,
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                  side: BorderSide(color: theme.colorScheme.outlineVariant),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      color: section.color,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          UpdateText(
                            ticket.matchTitle,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          UpdateText(
                            Formatters.dateTime(ticket.kickoff),
                            style: const TextStyle(color: Colors.white70),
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
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: QrImageView(
                              data: TicketQr.payload(ticket),
                              size: 220,
                              backgroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          UpdateText(
                            ticket.code,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontFamily: 'monospace',
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _Row(label: 'Zone', value: section.name),
                          _Row(label: 'Row', value: '${ticket.row}'),
                          _Row(label: 'Seat', value: '${ticket.seatNumber}'),
                          _Row(label: 'Name', value: ticket.holderName),
                          _Row(
                            label: 'Price',
                            value: Formatters.currency(ticket.price),
                          ),
                          const SizedBox(height: 12),
                          FutureBuilder<DateTime?>(
                            future: _usedAt,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState !=
                                  ConnectionState.done) {
                                return const SizedBox(height: 32);
                              }
                              final used = snapshot.data;
                              final color = used == null
                                  ? AppColors.green
                                  : AppColors.red;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: UpdateText(
                                  used == null
                                      ? 'VALID'
                                      : 'USED  ${Formatters.dateTime(used)}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: color,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              UpdateText(
                'Show this QR code at the gate. Turn the screen brightness up.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          UpdateText(label, style: Theme.of(context).textTheme.bodyMedium),
          Flexible(
            child: UpdateText(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
