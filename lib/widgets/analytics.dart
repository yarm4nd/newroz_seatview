import '../core/update_text.dart';
import 'dart:async';

import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../services/live.dart';
import '../services/database_service.dart';

class StaffKey extends StatelessWidget {
  const StaffKey({super.key, this.onReady});
  final VoidCallback? onReady;
  @override
  Widget build(BuildContext context) => TextFormField(
    initialValue: Live.staff,
    obscureText: true,
    autocorrect: false,
    enableSuggestions: false,
    decoration: InputDecoration(
      labelText: local(context,'Staff access key'),
      prefixIcon: Icon(Icons.lock_outline),
    ),
    onChanged: (v) => Live.staff = v.trim(),
    onFieldSubmitted: (_) => onReady?.call(),
  );
}

class MatchCharts extends StatefulWidget {
  const MatchCharts({super.key});
  @override
  State<MatchCharts> createState() => _MatchChartsState();
}

class _MatchChartsState extends State<MatchCharts> {
  List rows = [];
  bool loading = false, failed = false, first = true;
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(const Duration(seconds: 5), (_) => load());
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  Future<void> load() async {
    if (loading) return;
    loading = true;
    try {
      if (Live.enabled) {
        rows = (await Live.call('stats'))['rows'];
      } else {
        final db = DatabaseService.instance;
        final grouped = <String, List<dynamic>>{};
        final used = await db.usedCodes();
        for (final t in await db.getTickets()) {
          final r = grouped.putIfAbsent(
            t.matchId,
            () => [t.matchTitle, 0, 0, 0, t.matchId],
          );
          r[1] += t.price;
          r[2]++;
          if (used.contains(t.code)) r[3]++;
        }
        rows = grouped.values.toList();
      }
      failed = false;
    } catch (_) {
      failed = true;
      rows = [];
    } finally {
      loading = false;
      first = false;
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    int sum(int column) => rows.fold<int>(0, (n, r) => n + (r[column] as int));
    final peak = rows.fold<int>(1, (n, r) => r[1] > n ? r[1] : n);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: UpdateText(
                    Live.enabled ? 'Shared ticket sales' : 'Match performance',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                IconButton(onPressed: load, icon: const Icon(Icons.refresh)),
              ],
            ),
            if (Live.enabled) StaffKey(onReady: load),
            const SizedBox(height: 12),
            if (first)
              const LinearProgressIndicator()
            else if (failed)
              const UpdateText('Unable to load. Check staff key and connection.')
            else if (rows.isEmpty)
              const UpdateText('No tickets sold yet.')
            else ...[
              UpdateText(
                Formatters.currency(sum(1)),
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              UpdateText('${sum(3)} admitted  /  ${sum(2)} sold'),
              for (final r in rows) ...[
                const Divider(height: 30),
                UpdateText(r[0], style: const TextStyle(fontWeight: FontWeight.bold)),
                UpdateText(r[4].toString().split('_').first),
                metric(
                  'Revenue',
                  Formatters.currency(r[1]),
                  r[1] / peak,
                  Colors.teal,
                ),
                metric(
                  'Entry',
                  '${r[3]} / ${r[2]}  ·  ${(100 * r[3] / r[2]).round()}%',
                  r[3] / r[2],
                  Colors.blue,
                ),
              ],
              const SizedBox(height: 16),
              const UpdateText(
                'Revenue bars compare with the highest grossing match. Entry shows scanned tickets as a share of sales.',
                style: TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget metric(String name, String value, double fraction, Color color) =>
      Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          children: [
            Row(children: [UpdateText(name), const Spacer(), UpdateText(value)]),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: fraction,
              minHeight: 9,
              borderRadius: BorderRadius.circular(6),
              color: color,
              backgroundColor: color.withValues(alpha: .13),
            ),
          ],
        ),
      );
}
