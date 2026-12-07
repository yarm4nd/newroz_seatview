import 'package:flutter/material.dart';

import 'membership_screen.dart';
import 'shop_screen.dart';
import 'store_tickets_tab.dart';

/// One place to buy tickets, shop and join membership, like the Barça store.
class StoreScreen extends StatelessWidget {
  const StoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Row(
            children: [
              Icon(Icons.storefront),
              SizedBox(width: 10),
              Text(
                'STORE',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'TICKETS'),
              Tab(text: 'SHOP'),
              Tab(text: 'MEMBERSHIP'),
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
