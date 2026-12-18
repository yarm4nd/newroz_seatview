import '../services/push_locale.dart';
import '../providers/locale_provider.dart';
import '../core/update_text.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/league_match.dart';
import '../models/app_user.dart';
import '../providers/admin_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/booking_provider.dart';
import '../services/database_service.dart';
import '../services/live.dart';
import '../widgets/team_crest.dart';
import 'match_detail_screen.dart';
import 'stadium_screen.dart';
import 'ticket_qr_screen.dart';

const ink = Color(0xff102231),
    mint = Color(0xff80f6c3),
    ruby = Color(0xffbd1639);
void showClub(BuildContext c, Widget page) =>
    Navigator.push(c, MaterialPageRoute(builder: (_) => page));
List<LeagueMatch> games(AdminProvider admin) {
  final list = admin.matches.where((m) => m.involvesNewroz).toList()
    ..sort((a, b) => a.kickoff.compareTo(b.kickoff));
  final now = DateTime.now();
  int priority(LeagueMatch m) => switch (admin.phase(m)) {
        'Live' || 'Half-time' => 0,
        'Full-time' => DateUtils.isSameDay(now, m.day) ? 2 : 4,
        _ => DateUtils.isSameDay(now, m.day)
            ? 1
            : m.kickoff.isAfter(now)
                ? 3
                : 4
      };
  list.sort((a, b) {
    final d = priority(a).compareTo(priority(b));
    return d != 0
        ? d
        : priority(a) == 4
            ? b.kickoff.compareTo(a.kickoff)
            : a.kickoff.compareTo(b.kickoff);
  });
  return list;
}

String stamp(LeagueMatch m) =>
    DateFormat('EEE, d MMM yyyy').format(m.day) +
    (m.timeConfirmed
        ? '   ·   ${DateFormat('HH:mm').format(m.kickoff)}'
        : '   ·   TBC');

class ClubPanel extends StatefulWidget {
  const ClubPanel({super.key});
  @override
  State<ClubPanel> createState() => _ClubPanelState();
}

class _ClubPanelState extends State<ClubPanel> {
  StreamSubscription<RemoteMessage>? foreground;
  Future<void> listen() async {
    if (kIsWeb ||
        !Live.enabled ||
        ![TargetPlatform.iOS, TargetPlatform.android]
            .contains(defaultTargetPlatform)) return;
    try {
      if ((await SharedPreferences.getInstance()).getBool('scorePush') ==
              true &&
          Firebase.apps.isEmpty) await Firebase.initializeApp();
      if (!mounted) return;
      foreground = FirebaseMessaging.onMessage.listen((message) {
        final n = message.notification;
        if (mounted && n != null)
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: UpdateText(
                  [n.title, n.body].whereType<String>().join(' · '))));
      });
    } catch (_) {/* Inbox stays available without Firebase. */}
  }

  late final Timer timer;
  @override
  void initState() {
    super.initState();
    listen();
    timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    foreground?.cancel();
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final m = games(admin).firstOrNull;
    final today = m != null && DateUtils.isSameDay(m.day, DateTime.now());
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const Expanded(
            child: UpdateText('NEWROZ  /  MATCH HUB',
                style: TextStyle(
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 14))),
        IconButton(
            tooltip: local(context, 'Notifications'),
            onPressed: () => showClub(context, const Alerts()),
            icon: Badge(
                isLabelVisible: admin.feed.isNotEmpty,
                child: const Icon(Icons.notifications_none_rounded)))
      ]),
      if (m != null) ...[
        Board(m),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: today ? ruby : ink,
                      foregroundColor: Colors.white),
                  onPressed: () => showClub(context, GamePage(m, day: true)),
                  icon: const Icon(Icons.stadium_outlined),
                  label: const UpdateText('Match Day'))),
          const SizedBox(width: 8),
          Expanded(
              child: OutlinedButton.icon(
                  onPressed: () => showClub(context, GamePage(m)),
                  icon: const Icon(Icons.sports_soccer),
                  label: const UpdateText('Match center')))
        ]),
      ],
      const SizedBox(height: 10),
      Material(
          color: const Color(0xffd9faef),
          borderRadius: BorderRadius.circular(18),
          child: ListTile(
              textColor: ink,
              iconColor: ink,
              leading: const Icon(Icons.badge_outlined, size: 32),
              title: const UpdateText('Fan Passport',
                  style: TextStyle(fontWeight: FontWeight.w900)),
              subtitle: const UpdateText('Check-ins, points & rewards'),
              trailing: const Icon(Icons.arrow_forward_rounded),
              onTap: () => showClub(context, const Passport()))),
    ]);
  }
}

class Board extends StatelessWidget {
  const Board(this.m, {super.key});
  final LeagueMatch m;
  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final phase = admin.phase(m);
    final today = DateUtils.isSameDay(m.day, DateTime.now());
    final label = phase.isNotEmpty
        ? phase.toUpperCase()
        : today
            ? 'MATCH DAY'
            : m.kickoff.isAfter(DateTime.now())
                ? 'UP NEXT'
                : 'PAST FIXTURE';
    Widget side(String team) => Expanded(
            child: Column(children: [
          TeamCrest(name: team, size: 56),
          const SizedBox(height: 10),
          UpdateText(team,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold))
        ]));
    return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
                colors: [ink, Color(0xff075349)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight)),
        child: Stack(children: [
          const Positioned(
              right: -55,
              top: -60,
              child: Icon(Icons.sports_soccer,
                  size: 248, color: Color(0x0fffffff))),
          Padding(
              padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
              child: Column(children: [
                UpdateText(
                    '${m.away.endsWith("(demo)") ? "DEMO   /   " : ""}$label',
                    style: const TextStyle(
                        color: mint,
                        letterSpacing: 2,
                        fontSize: 12,
                        fontWeight: FontWeight.w900)),
                const SizedBox(height: 18),
                Row(children: [
                  side(m.home),
                  UpdateText(admin.scoreFor(m) ?? 'VS',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900)),
                  side(m.away)
                ]),
                const SizedBox(height: 18),
                UpdateText(stamp(m),
                    style: const TextStyle(color: Colors.white70)),
                if (admin.feedError)
                  const UpdateText('Offline · Last known score',
                      style: TextStyle(color: Colors.amber))
              ]))
        ]));
  }
}

class GamePage extends StatefulWidget {
  const GamePage(this.match, {super.key, this.day = false});
  final LeagueMatch match;
  final bool day;
  @override
  State<GamePage> createState() => _GameState();
}

class _GameState extends State<GamePage> {
  late LeagueMatch m = widget.match;
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    final user = context.watch<AuthProvider>().user;
    final tickets = context.watch<BookingProvider>().tickets.where((t) =>
        t.matchId == m.id &&
        user != null &&
        AppUser.normalizePhone(t.phone) == AppUser.normalizePhone(user.phone));
    final left = m.kickoff.difference(DateTime.now());
    final events = admin.feed.where((e) => e['match'] == m.id);
    final options = {for (final g in games(admin)) g.id: g, m.id: m};
    return Scaffold(
        appBar: AppBar(
            title: UpdateText(widget.day ? 'Match Day' : 'Live match center')),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 650),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  DropdownButton<String>(
                      isExpanded: true,
                      value: m.id,
                      items: [
                        for (final g in options.values)
                          DropdownMenuItem(
                              value: g.id,
                              child: UpdateText(
                                  '${DateFormat("d MMM").format(g.day)} · ${g.home} v ${g.away}',
                                  overflow: TextOverflow.ellipsis))
                      ],
                      onChanged: (id) => setState(() => m = options[id]!)),
                  Board(m),
                  const SizedBox(height: 16),
                  if (widget.day) ...[
                    if (m.timeConfirmed &&
                        !left.isNegative &&
                        admin.phase(m).isEmpty)
                      Center(
                          child: UpdateText(
                              'Kickoff in ${left.inDays}d ${left.inHours % 24}h ${left.inMinutes % 60}m ${left.inSeconds % 60}s',
                              style: Theme.of(context).textTheme.titleMedium)),
                    if (m.isNewrozHome)
                      ListTile(
                          leading: const Icon(Icons.directions),
                          title: const UpdateText('Newroz Stadium'),
                          subtitle: const UpdateText('Sulaymaniyah · Open map'),
                          onTap: () async {
                            final opened = await launchUrl(Uri.https(
                                'www.google.com', '/maps/search/', {
                              'api': '1',
                              'query': 'Newroz Stadium Sulaymaniyah Iraq'
                            }));
                            if (!opened && context.mounted)
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: UpdateText('Map unavailable')));
                          })
                    else
                      const ListTile(title: UpdateText('Away fixture')),
                    for (final t in tickets)
                      Card(
                          child: ListTile(
                              leading: const Icon(Icons.qr_code),
                              title: UpdateText(
                                  'Zone ${t.sectionId} · Row ${t.row} · Seat ${t.seatNumber}'),
                              subtitle: const UpdateText('Open gate pass'),
                              onTap: () => showClub(
                                  context, TicketQrScreen(ticket: t)))),
                    if (tickets.isEmpty)
                      const UpdateText(
                          'No matching ticket for your profile phone. Check My tickets for other bookings.'),
                    if (m.canBookTickets && admin.phase(m).isEmpty)
                      FilledButton(
                          onPressed: () =>
                              showClub(context, StadiumScreen(match: m)),
                          child: const UpdateText('Choose seats')),
                  ],
                  ListTile(
                      leading: const Icon(Icons.groups),
                      title: const UpdateText('Lineups & match details'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () =>
                          showClub(context, MatchDetailScreen(match: m))),
                  const Divider(),
                  UpdateText('Match timeline',
                      style: Theme.of(context).textTheme.titleLarge),
                  UpdateText(Live.enabled
                      ? 'Club updates · refreshes every 5 seconds'
                      : 'Local updates · Admin → Matches'),
                  if (events.isEmpty)
                    const Padding(
                        padding: EdgeInsets.all(20),
                        child: UpdateText('No events published yet.')),
                  for (final e in events) eventTile(e)
                ]))));
  }
}

Widget eventTile(Map e) => Card(
    child: ListTile(
        leading: const Icon(Icons.sports_soccer),
        title: UpdateText("${e['home']}  ${e['h']} – ${e['a']}  ${e['away']}"),
        subtitle: UpdateText(
            "${DateFormat('d MMM HH:mm').format(DateTime.fromMillisecondsSinceEpoch(e['time']))} · ${e['phase']}\n${e['note']}"
                .trim())));

class Passport extends StatefulWidget {
  const Passport({super.key});
  @override
  State<Passport> createState() => _PassportState();
}

class _PassportState extends State<Passport> {
  int? count;
  String? error;
  int design = 0;
  final designs = ['Classic', 'Emerald', 'Champions'];
  final colors = [ink, const Color(0xff006955), const Color(0xff86223c)];
  final costs = [0, 100, 300];
  late final user = context.read<AuthProvider>().user;
  String get keyName => 'passport_${user?.id}';
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final tickets = context.read<BookingProvider>().tickets;
    try {
      final prefs = await SharedPreferences.getInstance();
      final phone = AppUser.normalizePhone(user?.phone ?? '');
      final seen = <String>{};
      if (Live.enabled) {
        for (final t in (await Live.call('mine'))['tickets']) {
          if (t['used'] != null && AppUser.normalizePhone(t['phone']) == phone)
            seen.add(t['match_id']);
        }
      } else {
        final codes = await DatabaseService.instance.usedCodes();
        for (final t in tickets) {
          if (codes.contains(t.code) &&
              AppUser.normalizePhone(t.phone) == phone) seen.add(t.matchId);
        }
      }
      if (mounted)
        setState(() {
          error = null;
          count = seen.length;
          design = prefs.getInt(keyName) ?? 0;
          if (costs[design] > seen.length * 100) design = 0;
        });
    } catch (_) {
      if (mounted)
        setState(() => error = 'Check-ins unavailable. Tap refresh.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = (count ?? 0) * 100;
    return Scaffold(
        appBar: AppBar(title: const UpdateText('Fan Passport'), actions: [
          IconButton(onPressed: load, icon: const Icon(Icons.refresh))
        ]),
        body: Center(
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 550),
                child: ListView(padding: const EdgeInsets.all(18), children: [
                  if (user == null)
                    const UpdateText('Sign in to see your passport.')
                  else if (error != null)
                    UpdateText(error!)
                  else if (count == null)
                    const LinearProgressIndicator()
                  else ...[
                    Container(
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                                colors: [
                                  colors[design],
                                  Color.lerp(colors[design], Colors.black, .5)!
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight)),
                        padding: const EdgeInsets.all(24),
                        child: DefaultTextStyle(
                            style: const TextStyle(
                                color: Colors.white, fontSize: 15),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(children: [
                                    TeamCrest(name: 'Newroz'),
                                    SizedBox(width: 14),
                                    Expanded(
                                        child: UpdateText(
                                            'NEWROZ FC   /   FAN ID',
                                            style: TextStyle(
                                                color: mint,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 1)))
                                  ]),
                                  const SizedBox(height: 24),
                                  Text(user!.name,
                                      style: const TextStyle(
                                          fontSize: 25,
                                          fontWeight: FontWeight.bold)),
                                  UpdateText(
                                      'NZ • ${user!.id.toString().padLeft(6, "0")}'),
                                  const Divider(
                                      height: 32, color: Colors.white24),
                                  UpdateText(
                                      '$points points     /     $count matches attended')
                                ]))),
                    const SizedBox(height: 24),
                    UpdateText('Passport rewards',
                        style: Theme.of(context).textTheme.titleLarge),
                    const UpdateText(
                        'Earn 100 points per match after gate entry. Use your account phone when booking. Unlocked designs are yours to switch between.'),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(
                        value: (points / 300).clamp(0, 1).toDouble(),
                        minHeight: 8),
                    for (int i = 0; i < 3; i++)
                      ListTile(
                          leading: CircleAvatar(
                              backgroundColor: colors[i],
                              child:
                                  const Icon(Icons.star, color: Colors.white)),
                          title: UpdateText(designs[i]),
                          subtitle: UpdateText('${costs[i]} points'),
                          trailing: Icon(points < costs[i]
                              ? Icons.lock_outline
                              : i == design
                                  ? Icons.check_circle
                                  : Icons.palette_outlined),
                          onTap: points < costs[i]
                              ? null
                              : () async {
                                  await (await SharedPreferences.getInstance())
                                      .setInt(keyName, i);
                                  if (mounted) setState(() => design = i);
                                })
                  ]
                ]))));
  }
}

class Alerts extends StatefulWidget {
  const Alerts({super.key});
  @override
  State<Alerts> createState() => _AlertsState();
}

class _AlertsState extends State<Alerts> {
  bool enabled = false, busy = true;
  String status = '';
  bool get mobile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted)
        setState(() {
          enabled = p.getBool('scorePush') ?? false;
          busy = false;
        });
    });
  }

  Future<void> toggle(bool value) async {
    final code = context.read<LocaleProvider>().language.code;
    setState(() => busy = true);
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      if (value) {
        final result = await messaging.requestPermission();
        if (result.authorizationStatus == AuthorizationStatus.denied) {
          status = 'Allow notifications in phone settings.';
          return;
        }
      }
      await setScoreTopic(value, code);
      enabled = value;
      status = value ? 'Subscribed to club scores.' : 'Unsubscribed.';
    } catch (_) {
      status =
          'Could not connect. Check Firebase configuration, network and phone permissions.';
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = context.watch<AdminProvider>();
    return Scaffold(
        appBar: AppBar(title: const UpdateText('Notifications')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          SwitchListTile(
              value: enabled,
              onChanged:
                  mobile && !busy && (Live.enabled || enabled) ? toggle : null,
              title: const UpdateText('Match push notifications'),
              subtitle: UpdateText(!mobile
                  ? 'Mobile push is available on Android and iOS.'
                  : !Live.enabled
                      ? 'Connect the shared server for push alerts.'
                      : 'Score updates and final results on this device')),
          if (status.isNotEmpty) UpdateText(status),
          const Divider(),
          UpdateText('Club inbox',
              style: Theme.of(context).textTheme.titleLarge),
          if (admin.feed.isEmpty)
            const UpdateText('Staff score updates appear here.'),
          for (final e in admin.feed) eventTile(e)
        ]));
  }
}
