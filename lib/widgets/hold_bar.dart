import '../core/update_text.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/booking_provider.dart';
import '../services/live.dart';

class HoldBar extends StatelessWidget {
  const HoldBar({super.key});
  @override
  Widget build(BuildContext context) {
    final b = context.watch<BookingProvider>();
    final s = b.seconds;
    final label = b.offline
        ? 'Connection lost · Retrying'
        : Live.enabled
        ? 'Live seats'
        : 'Local only';
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(b.offline ? Icons.cloud_off : Icons.timer_outlined, size: 18),
          const SizedBox(width: 6),
          Flexible(child: UpdateText(label)),
          if (b.selectedCount > 0) ...[
            UpdateText(
              '   ${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: s < 60 ? Colors.red : null,
              ),
            ),
            TextButton(
              onPressed: b.busy ? null : b.clearSelection,
              child: const UpdateText('Release'),
            ),
          ] else
            const SizedBox(height: 34),
        ],
      ),
    );
  }
}
