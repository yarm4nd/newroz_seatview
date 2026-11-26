import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/ticket.dart';
import '../providers/booking_provider.dart';

/// Admin view of every ticket sold: search, totals and cancel.
class AdminTicketsScreen extends StatefulWidget {
  const AdminTicketsScreen({super.key});

  @override
  State<AdminTicketsScreen> createState() => _AdminTicketsScreenState();
}

class _AdminTicketsScreenState extends State<AdminTicketsScreen> {
  String _query = '';

  bool _matches(Ticket ticket) {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return ticket.holderName.toLowerCase().contains(q) ||
        ticket.phone.toLowerCase().contains(q) ||
        ticket.code.toLowerCase().contains(q) ||
        ticket.seatKey.toLowerCase().contains(q);
  }

  Future<void> _cancel(Ticket ticket) async {
    final booking = context.read<BookingProvider>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel ticket?'),
        content: Text(
          '${ticket.holderName} â€¢ seat ${ticket.seatKey}\n'
          'The seat will be released.',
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

    await booking.cancelTicket(ticket);
    messenger.showSnackBar(const SnackBar(content: Text('Ticket cancelled.')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final booking = context.watch<BookingProvider>();

    if (booking.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final all = booking.tickets;
    final shown = all.where(_matches).toList();
    final revenue = all.fold<int>(0, (sum, t) => sum + t.price);

    return Material(
      color: Colors.transparent,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Tickets sold',
                        value: '${all.length}',
                        icon: Icons.confirmation_number_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Revenue',
                        value: Formatters.currency(revenue),
                        icon: Icons.payments_outlined,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: const InputDecoration(
                    hintText: 'Search name, phone, code or seat',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),
              Expanded(
                child: shown.isEmpty
                    ? Center(
                        child: Text(
                          all.isEmpty ? 'No tickets yet' : 'No results',
                          style: theme.textTheme.titleMedium,
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: shown.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final ticket = shown[index];
                          return Card(
                            elevation: 0,
                            margin: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: BorderSide(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: ticket.section.color,
                                child: Text(
                                  ticket.sectionId,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              title: Text(
                                ticket.holderName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${ticket.phone}\n'
                                'Row ${ticket.row} â€¢ Seat ${ticket.seatNumber} â€¢ '
                                '${Formatters.currency(ticket.price)}\n'
                                '${ticket.code}',
                              ),
                              isThreeLine: true,
                              trailing: IconButton(
                                tooltip: 'Cancel ticket',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => _cancel(ticket),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.labelMedium),
                  Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
