import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/translator.dart';
import '../providers/locale_provider.dart';

import 'membership_screen.dart';
import 'shop_screen.dart';
import 'store_tickets_tab.dart';

/// One place to buy tickets, shop and join membership, like the Barça store.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleProvider>().language;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              const Icon(Icons.storefront),
              const SizedBox(width: 10),
              Text(
                Tr.text(lang, 'Store').toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          bottom: TabBar(
            tabs: [
              Tab(text: Tr.text(lang, 'Tickets').toUpperCase()),
              Tab(text: Tr.text(lang, 'Shop').toUpperCase()),
              Tab(text: Tr.text(lang, 'Membership').toUpperCase()),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            StoreTicketsTab(),
            ShopScreen(),
            MembershipScreen(),
          ],
        ),
      ),
    );
  }
}
