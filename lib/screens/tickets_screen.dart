import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/ticket.dart';
import '../providers/booking_provider.dart';
import 'ticket_qr_screen.dart';

/// All tickets bought on this device. Tap a ticket to show its QR code.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    final tickets = booking.tickets;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My tickets')),
      body: booking.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tickets.isEmpty
              ? const _EmptyState()
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                          child: Text(
                            'Tap a ticket to show its QR code',
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                        Expanded(
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: tickets.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) => GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) =>
                                      TicketQrScreen(ticket: tickets[index]),
                                ),
                              ),
                              child: _TicketCard(
                                ticket: tickets[index],
                                onCancel: () =>
                                    _confirmCancel(context, tickets[index]),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, Ticket ticket) async {
    final booking = context.read<BookingProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel ticket?'),
        content: Text(
          '${ticket.matchTitle}\n'
          'Seat ${ticket.sectionId}-${ticket.row}-${ticket.seatNumber} will be '
          'released for other fans.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Cancel ticket'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final done = await booking.cancelTicket(ticket);
    if (!done) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Tickets cannot be cancelled after the match starts.'),
        ),
      );
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            size: 64,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text('No tickets yet', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text('Your booked seats will appear here.',
              style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket, required this.onCancel});

  final Ticket ticket;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final section = ticket.section;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 8, color: section.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.matchTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.dateTime(ticket.kickoff),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '${section.name} • Row ${ticket.row} • Seat ${ticket.seatNumber}',
                    ),
                    const SizedBox(height: 4),
                    Text(
                      ticket.holderName,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            ticket.code,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontFamily: 'monospace',
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                        Text(
                          Formatters.currency(ticket.price),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.qr_code_2, color: theme.colorScheme.primary),
                if (ticket.canCancel)
                  IconButton(
                    tooltip: 'Cancel ticket',
                    onPressed: onCancel,
                    icon: const Icon(Icons.delete_outline),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Tooltip(
                      message: 'Cannot cancel after the match starts',
                      child: Icon(Icons.lock_outline),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
