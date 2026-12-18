import '../core/update_text.dart';
import '../widgets/hold_bar.dart';
import '../widgets/stadium_3d_view.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../providers/booking_provider.dart';
import 'booking_screen.dart';

/// Step 3: review the selected seats before entering personal details.
class PreviewScreen extends StatelessWidget {
  const PreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    final seats = booking.selectedSeats;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const UpdateText('Review your seats')),
      body: seats.isEmpty
          ? const Center(child: UpdateText('No seats selected'))
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: seats.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final seat = seats[index];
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
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => SeatView(seat)),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: seat.section.color,
                          child: UpdateText(
                            seat.sectionId,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        title: UpdateText(seat.section.name),
                        subtitle: UpdateText('${seat.label}\nView in 360° ↗'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            UpdateText(Formatters.currency(seat.section.price)),
                            IconButton(
                              tooltip: local(context,'Remove seat'),
                              icon: const Icon(Icons.close),
                              onPressed: () => context
                                  .read<BookingProvider>()
                                  .removeSelected(seat.key),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
      bottomNavigationBar: seats.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const HoldBar(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        UpdateText('Total', style: theme.textTheme.titleMedium),
                        UpdateText(
                          Formatters.currency(booking.totalPrice),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const BookingScreen(),
                        ),
                      ),
                      child: const UpdateText('Enter your details'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
