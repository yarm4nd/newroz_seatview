import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/theme.dart';
import '../providers/locale_provider.dart';

class _TicketStore {
  const _TicketStore({
    required this.nameEn,
    required this.nameKu,
    required this.nameAr,
    required this.areaEn,
    required this.areaKu,
    required this.areaAr,
    required this.hoursEn,
    required this.hoursKu,
    required this.hoursAr,
    required this.phone,
    required this.lat,
    required this.lng,
    required this.isMain,
  });

  final String nameEn;
  final String nameKu;
  final String nameAr;
  final String areaEn;
  final String areaKu;
  final String areaAr;
  final String hoursEn;
  final String hoursKu;
  final String hoursAr;
  final String phone;
  final double lat;
  final double lng;
  final bool isMain;

  String name(AppLanguage l) => l == AppLanguage.kurdish ? nameKu : l == AppLanguage.arabic ? nameAr : nameEn;
  String area(AppLanguage l) => l == AppLanguage.kurdish ? areaKu : l == AppLanguage.arabic ? areaAr : areaEn;
  String hours(AppLanguage l) => l == AppLanguage.kurdish ? hoursKu : l == AppLanguage.arabic ? hoursAr : hoursEn;
}

class TicketStoresScreen extends StatelessWidget {
  const TicketStoresScreen({super.key});

  String _tr(AppLanguage lang, String en, String ku, String ar) {
    if (lang == AppLanguage.kurdish) return ku;
    if (lang == AppLanguage.arabic) return ar;
    return en;
  }

  static const List<_TicketStore> _stores = [
    _TicketStore(
      nameEn: 'Newroz Stadium Main Ticket Office',
      nameKu: '\u0646\u0648\u0648\u0633\u06CC\u0646\u06AF\u06D5\u06CC \u0633\u06D5\u0631\u06D5\u06A9\u06CC \u06CC\u0627\u0631\u06CC\u06AF\u0627\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632',
      nameAr: '\u0634\u0628\u0627\u0643 \u062A\u0630\u0627\u0643\u0631 \u0645\u0644\u0639\u0628 \u0646\u0648\u0631\u0648\u0632 \u0627\u0644\u0631\u0626\u064A\u0633\u064A',
      areaEn: 'Gate 1, Newroz International Stadium, Sulaymaniyah',
      areaKu: '\u062F\u06D5\u0631\u06AF\u0627\u06CC \u0661\u060C \u06CC\u0627\u0631\u06CC\u06AF\u0627\u06CC \u0646\u06CE\u0648\u062F\u06D5\u0648\u06B5\u06D5\u062A\u06CC \u0646\u06D5\u0648\u0631\u06C6\u0632\u060C \u0633\u0644\u06CE\u0645\u0627\u0646\u06CC',
      areaAr: '\u0627\u0644\u0628\u0648\u0627\u0628\u0629 \u0661\u060C \u0645\u0644\u0639\u0628 \u0646\u0648\u0631\u0648\u0632 \u0627\u0644\u062F\u0648\u0644\u064A\u060C \u0627\u0644\u0633\u0644\u064A\u0645\u0627\u0646\u064A\u0629',
      hoursEn: 'Daily • 10:00 AM – 9:00 PM',
      hoursKu: '\u0695\u06C6\u0698\u0627\u0646\u06D5 • \u0661\u0660:\u0660\u0660 \u0628\u06D5\u06CC\u0627\u0646\u06CC – \u0669:\u0660\u0660 \u0634\u06D5\u0648',
      hoursAr: '\u064A\u0648\u0645\u064A\u0627\u064B • \u0661\u0660:\u0660\u0660 \u0635\u0628\u0627\u062D\u0627\u064B – \u0669:\u0660\u0660 \u0645\u0633\u0627\u0621\u064B',
      phone: '+964 770 150 2026',
      lat: 35.5613,
      lng: 45.4309,
      isMain: true,
    ),
    _TicketStore(
      nameEn: 'Salim Street Official Club Store',
      nameKu: '\u0641\u0631\u06C6\u0634\u06AF\u0627\u06CC \u0641\u06D5\u0631\u0645\u06CC \u0634\u06D5\u0642\u0627\u0645\u06CC \u0633\u0627\u0644\u0645',
      nameAr: '\u0645\u062A\u062C\u0631 \u0627\u0644\u0646\u0627\u062F\u064A \u0627\u0644\u0631\u0633\u0645\u064A - \u0634\u0627\u0631\u0639 \u0633\u0627\u0644\u0645',
      areaEn: 'Salim Street, Near Saholaka, Sulaymaniyah',
      areaKu: '\u0634\u06D5\u0642\u0627\u0645\u06CC \u0633\u0627\u0644\u0645\u060C \u0646\u0632\u06CC\u06A9 \u0633\u06D5\u0647\u06C6\u06B5\u06D5\u06A9\u06D5\u060C \u0633\u0644\u06CE\u0645\u0627\u0646\u06CC',
      areaAr: '\u0634\u0627\u0631\u0639 \u0633\u0627\u0644\u0645\u060C \u0642\u0631\u0628 \u0633\u0647\u0648\u0644\u0643\u0629\u060C \u0627\u0644\u0633\u0644\u064A\u0645\u0627\u0646\u064A\u0629',
      hoursEn: 'Sat – Thu • 11:00 AM – 10:00 PM',
      hoursKu: '\u0634\u06D5\u0645\u0645\u06D5 – \u067E\u06CE\u0646\u062C\u0634\u06D5\u0645\u0645\u06D5 • \u0661\u0661:\u0660\u0660 – \u0661\u0660:\u0660\u0660',
      hoursAr: '\u0627\u0644\u0633\u0628\u062A – \u0627\u0644\u062E\u0645\u064A\u0633 • \u0661\u0661:\u0660\u0660 – \u0661\u0660:\u0660\u0660',
      phone: '+964 750 445 8810',
      lat: 35.5572,
      lng: 45.4357,
      isMain: false,
    ),
    _TicketStore(
      nameEn: 'Majidi Mall Ticket Kiosk',
      nameKu: '\u06A9\u06C6\u0634\u06A9\u06CC \u0628\u0644\u06CC\u062A \u0644\u06D5 \u0645\u0627\u062C\u062F\u06CC \u0645\u06C6\u06B5',
      nameAr: '\u0643\u0634\u0643 \u062A\u0630\u0627\u0643\u0631 \u0645\u0627\u062C\u062F\u064A \u0645\u0648\u0644',
      areaEn: 'Ground Floor, Majidi Mall, Sulaymaniyah',
      areaKu: '\u0646\u0647\u06C6\u0645\u06CC \u0632\u06D5\u0645\u06CC\u0646\u06CC\u060C \u0645\u0627\u062C\u062F\u06CC \u0645\u06C6\u06B5\u060C \u0633\u0644\u06CE\u0645\u0627\u0646\u06CC',
      areaAr: '\u0627\u0644\u0637\u0627\u0628\u0642 \u0627\u0644\u0623\u0631\u0636\u064A\u060C \u0645\u0627\u062C\u062F\u064A \u0645\u0648\u0644\u060C \u0627\u0644\u0633\u0644\u064A\u0645\u0627\u0646\u064A\u0629',
      hoursEn: 'Daily • 12:00 PM – 11:00 PM',
      hoursKu: '\u0695\u06C6\u0698\u0627\u0646\u06D5 • \u0661\u0662:\u0660\u0660 \u0646\u06CC\u0648\u06D5\u0695\u06C6 – \u0661\u0661:\u0660\u0660 \u0634\u06D5\u0648',
      hoursAr: '\u064A\u0648\u0645\u064A\u0627\u064B • \u0661\u0662:\u0660\u0660 \u0638\u0647\u0631\u0627\u064B – \u0661\u0661:\u0660\u0660 \u0645\u0633\u0627\u0621\u064B',
      phone: '+964 771 902 3340',
      lat: 35.5689,
      lng: 45.3881,
      isMain: false,
    ),
    _TicketStore(
      nameEn: 'Bakhtiari Fan & Ticket Center',
      nameKu: '\u0633\u06D5\u0646\u062A\u06D5\u0631\u06CC \u0647\u0627\u0646\u062F\u06D5\u0631\u0627\u0646 \u0648 \u0628\u0644\u06CC\u062A - \u0628\u06D5\u062E\u062A\u06CC\u0627\u0631\u06CC',
      nameAr: '\u0645\u0631\u0643\u0632 \u0627\u0644\u0645\u0634\u062C\u0639\u064A\u0646 \u0648\u0627\u0644\u062A\u0630\u0627\u0643\u0631 - \u0628\u062E\u062A\u064A\u0627\u0631\u064A',
      areaEn: 'Bakhtiari Main Street, Sulaymaniyah',
      areaKu: '\u0634\u06D5\u0642\u0627\u0645\u06CC \u0633\u06D5\u0631\u06D5\u06A9\u06CC \u0628\u06D5\u062E\u062A\u06CC\u0627\u0631\u06CC\u060C \u0633\u0644\u06CE\u0645\u0627\u0646\u06CC',
      areaAr: '\u0634\u0627\u0631\u0639 \u0628\u062E\u062A\u064A\u0627\u0631\u064A \u0627\u0644\u0631\u0626\u064A\u0633\u064A\u060C \u0627\u0644\u0633\u0644\u064A\u0645\u0627\u0646\u064A\u0629',
      hoursEn: 'Daily • 2:00 PM – 10:00 PM',
      hoursKu: '\u0695\u06C6\u0698\u0627\u0646\u06D5 • \u0662:\u0660\u0660 \u062F\u0648\u0627\u06CC \u0646\u06CC\u0648\u06D5\u0695\u06C6 – \u0661\u0660:\u0660\u0660 \u0634\u06D5\u0648',
      hoursAr: '\u064A\u0648\u0645\u064A\u0627\u064B • \u0662:\u0660\u0660 \u0638\u0647\u0631\u0627\u064B – \u0661\u0660:\u0660\u0660 \u0645\u0633\u0627\u0621\u064B',
      phone: '+964 770 812 5590',
      lat: 35.5651,
      lng: 45.4024,
      isMain: false,
    ),
  ];

  Future<void> _openMap(_TicketStore store) async {
    final uri = Uri.parse('https://google.com{store.lat},${store.lng}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void _showCallOptions(BuildContext context, _TicketStore store, AppLanguage lang) {
    final digits = store.phone.replaceAll(RegExp(r'[^0-9]'), '');
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(store.name(lang), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              const SizedBox(height: 4),
              Text(store.phone, style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w800, fontSize: 15)),
              const SizedBox(height: 16),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFF15803D), child: Icon(Icons.phone, color: Colors.white)),
                title: Text(_tr(lang, 'SIM Phone Call', '\u067E\u06D5\u06CC\u0648\u06D5\u0646\u062F\u06CC \u062A\u06D5\u0644\u06D5\u0641\u06C6\u0646\u06CC (SIM)', '\u0645\u0643\u0627\u0644\u0645\u0629 \u0647\u0627\u062A\u0641\u064A\u0629 (SIM)')),
                onTap: () {
                  Navigator.pop(ctx);
                  launchUrl(Uri.parse('tel:+$digits'));
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFF25D366), child: Icon(Icons.chat, color: Colors.white)),
                title: const Text('WhatsApp'),
                onTap: () {
                  Navigator.pop(ctx);
                  launchUrl(Uri.parse('https://wa.me'), mode: LaunchMode.externalApplication);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFF7360F2), child: Icon(Icons.phone_in_talk, color: Colors.white)),
                title: const Text('Viber'),
                onTap: () {
                  Navigator.pop(ctx);
                  launchUrl(Uri.parse('viber://chat?number=%2B$digits'), mode: LaunchMode.externalApplication);
                },
              ),
              ListTile(
                leading: const CircleAvatar(backgroundColor: Color(0xFF0088CC), child: Icon(Icons.send, color: Colors.white)),
                title: const Text('Telegram'),
                onTap: () {
                  Navigator.pop(ctx);
                  launchUrl(Uri.parse('https://t.me'), mode: LaunchMode.externalApplication);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

final lang = context.watch<LocaleProvider>().language;
return Scaffold(
appBar: AppBar(
title: Text(_tr(lang, 'Physical Ticket Stores', '\u0634\u0648\u06CE\u0646\u06CC \u0643\u0695\u06CC\u0646\u06CC \u0628\u0644\u06CC\u062A\u06CC \u06A9\u0627\u063A\u06D5\u0632', '\u0645\u0646\u0627\u0641\u0630 \u0628\u064A\u0639 \u0627\u0644\u062A\u0630\u0627\u0643\u0631 \u0627\u0644\u0648\u0631\u0642\u064A\u0629')),
),
body: Center(
child: ConstrainedBox(
constraints: const BoxConstraints(maxWidth: 640),
child: ListView(
padding: const EdgeInsets.all(16),
children: [
for (final s in _stores)
Card(
elevation: 0,
margin: const EdgeInsets.only(bottom: 12),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(18),
side: BorderSide(color: s.isMain ? AppColors.emerald : theme.colorScheme.outlineVariant, width: s.isMain ? 1.6 : 1),
),
child: Padding(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
children: [
CircleAvatar(
backgroundColor: AppColors.emerald.withValues(alpha: 0.14),
child: const Icon(Icons.location_on, color: AppColors.emerald),
),
const SizedBox(width: 12),
Expanded(child: Text(s.name(lang), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
Container(
padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
decoration: BoxDecoration(color: AppColors.green.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(10)),
child: Text(_tr(lang, 'Tickets Available', '\u0628\u0644\u06CC\u062A \u0628\u06D5\u0631\u062F\u06D5\u0633\u062A\u06D5', '\u0627\u0644\u062A\u0630\u0627\u0643\u0631 \u0645\u062A\u0648\u0641\u0631\u0629'), style: const TextStyle(color: AppColors.green, fontSize: 11, fontWeight: FontWeight.w800)),
),
],
),
const SizedBox(height: 10),
Row(children: [const Icon(Icons.map_outlined, size: 16, color: AppColors.emerald), const SizedBox(width: 8), Expanded(child: Text(s.area(lang)))]),
const SizedBox(height: 6),
Row(children: [const Icon(Icons.access_time, size: 16, color: AppColors.emerald), const SizedBox(width: 8), Expanded(child: Text(s.hours(lang), style: theme.textTheme.bodySmall))]),
const SizedBox(height: 6),
Row(children: [const Icon(Icons.phone_outlined, size: 16, color: AppColors.emerald), const SizedBox(width: 8), Text(s.phone, style: const TextStyle(fontWeight: FontWeight.w700))]),
const SizedBox(height: 12),
Row(
children: [
Expanded(
child: FilledButton.icon(
onPressed: () => _openMap(s),
icon: const Icon(Icons.directions, size: 18),
label: Text(_tr(lang, 'Open Map', '\u0646\u06D5\u062E\u0634\u06D5', '\u0627\u0644\u062E\u0631\u064A\u0637\u0629')),
),
),
const SizedBox(width: 10),
OutlinedButton.icon(
onPressed: () => _showCallOptions(context, s, lang),
icon: const Icon(Icons.phone, size: 18),
label: Text(_tr(lang, 'Call', '\u067E\u06D5\u06CC\u0648\u06D5\u0646\u062F\u06CC', '\u0627\u062A\u0635\u0627\u0644')),
),
],
),
],
),
),
),
],
),
),
),
);
}
}
