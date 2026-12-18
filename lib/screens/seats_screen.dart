import '../core/update_text.dart';
import '../widgets/hold_bar.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/seat.dart';
import '../providers/booking_provider.dart';
import '../widgets/booking_steps.dart';
import '../widgets/seat_widget.dart';
import '../widgets/selection_bar.dart';
import 'preview_screen.dart';

/// Step 2: pick seats inside one zone.
class SeatsScreen extends StatelessWidget {
  const SeatsScreen({super.key, required this.section});

  final StadiumSection section;

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    final seats = booking.seatsFor(section);

    return Scaffold(
      appBar: AppBar(
        title: UpdateText(section.name),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(34),
          child: Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: BookingSteps(current: 2),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: UpdateText(Formatters.currency(section.price))),
          ),
        ],
      ),
      body: Column(
        children: [
          const HoldBar(),
          const _Legend(),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const UpdateText('Find together  '),
              for (final n in [2, 3, 4, 5, 6])
                TextButton(
                  style: TextButton.styleFrom(minimumSize: const Size(36, 36)),
                  onPressed: () async {
                    final choices = <List<Seat>>[];
                    for (var i = 0; i <= seats.length - n; i++) {
                      final group = seats.sublist(i, i + n);
                      if (group.first.row == group.last.row &&
                          group.every((s) => s.status == SeatStatus.available))
                        choices.add(group);
                    }
                    double score(List<Seat> g) =>
                        (g.first.number +
                                (n - 1) / 2 -
                                (section.seatsPerRow + 1) / 2)
                            .abs() +
                        .4 * (g.first.row - section.rows / 2).abs();
                    choices.sort((a, b) => score(a).compareTo(score(b)));
                    if (choices.isEmpty ||
                        !await booking.change(choices.first)) {
                      if (context.mounted)
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: UpdateText(
                              'No group available or six-seat limit reached.',
                            ),
                          ),
                        );
                    }
                  },
                  child: UpdateText('$n'),
                ),
            ],
          ),
          Expanded(
            child: _SeatGrid(
              section: section,
              seats: seats,
              onSeatTap: (seat) => _onSeatTap(context, seat),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SelectionBar(
        count: booking.selectedCount,
        total: booking.totalPrice,
        onContinue: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const PreviewScreen())),
      ),
    );
  }

  void _onSeatTap(BuildContext context, Seat seat) async {
    final ok = await context.read<BookingProvider>().toggleSeat(seat);
    if (context.mounted && !ok && !seat.isBooked) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: UpdateText(
              'Seat unavailable. Check connection and the ${AppConstants.maxSeatsPerBooking}-seat limit.',
            ),
          ),
        );
    }
  }
}

/// Rows are built lazily; the grid scrolls sideways on narrow screens.
class _SeatGrid extends StatelessWidget {
  const _SeatGrid({
    required this.section,
    required this.seats,
    required this.onSeatTap,
  });

  final StadiumSection section;

  /// Ordered by row, then seat number (see `BookingProvider.seatsFor`).
  final List<Seat> seats;
  final ValueChanged<Seat> onSeatTap;

  static const double _seatSize = 30;
  static const double _gap = 2;
  static const double _labelWidth = 32;
  static const double _sidePadding = 8;

  @override
  Widget build(BuildContext context) {
    const cell = _seatSize + _gap * 2;
    final perRow = section.seatsPerRow;
    final width = _labelWidth + perRow * cell + _sidePadding * 2;

    final list = SizedBox(
      width: width,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(_sidePadding, 8, _sidePadding, 24),
        itemCount: section.rows + 2,
        itemBuilder: (context, index) {
          if (index == 0) return const _PitchDirection();
          if (index == 1) return _NumberHeader(perRow: perRow);

          final row = index - 1;
          final rowSeats = seats.sublist((row - 1) * perRow, row * perRow);
          return _SeatRow(
            row: row,
            seats: rowSeats,
            color: section.color,
            onSeatTap: onSeatTap,
          );
        },
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= width) return Center(child: list);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: list,
        );
      },
    );
  }
}

class _NumberHeader extends StatelessWidget {
  const _NumberHeader({required this.perRow});

  final int perRow;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Row(
        children: [
          const SizedBox(width: _SeatGrid._labelWidth),
          for (var n = 1; n <= perRow; n++)
            SizedBox(
              width: _SeatGrid._seatSize + _SeatGrid._gap * 2,
              child: Center(child: UpdateText('$n', style: style)),
            ),
        ],
      ),
    );
  }
}

class _SeatRow extends StatelessWidget {
  const _SeatRow({
    required this.row,
    required this.seats,
    required this.color,
    required this.onSeatTap,
  });

  final int row;
  final List<Seat> seats;
  final Color color;
  final ValueChanged<Seat> onSeatTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: _SeatGrid._labelWidth,
          child: UpdateText(
            'R$row',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
        for (final seat in seats)
          Padding(
            padding: const EdgeInsets.all(_SeatGrid._gap),
            child: SizedBox(
              width: _SeatGrid._seatSize,
              height: _SeatGrid._seatSize,
              child: SeatWidget(
                seat: seat,
                sectionColor: color,
                onTap: () => onSeatTap(seat),
              ),
            ),
          ),
      ],
    );
  }
}

class _PitchDirection extends StatelessWidget {
  const _PitchDirection();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.pitch,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
      ),
      child: const UpdateText(
        'PITCH',
        style: TextStyle(
          color: Colors.white,
          fontSize: 12,
          letterSpacing: 3,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 8,
        children: [
          _LegendItem(color: Colors.amber, label: "Held"),
          _LegendItem(color: Color(0x4D1C7ED6), label: 'Available'),

          _LegendItem(color: AppColors.green, label: 'Selected'),

          _LegendItem(color: AppColors.booked, label: 'Booked'),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        UpdateText(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
