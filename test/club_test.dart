import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:newroz_seatview/providers/admin_provider.dart';
import 'package:newroz_seatview/providers/auth_provider.dart';
import 'package:newroz_seatview/providers/booking_provider.dart';
import 'package:newroz_seatview/providers/membership_provider.dart';
import 'package:newroz_seatview/providers/locale_provider.dart';
import 'package:newroz_seatview/services/database_service.dart';
import 'package:newroz_seatview/screens/home_tab.dart';
import 'package:newroz_seatview/screens/club.dart';

void main() {
  testWidgets('Match hub and event timeline', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final admin = AdminProvider();
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider.value(value: admin),
      ChangeNotifierProvider(
          create: (_) => AuthProvider(DatabaseService.instance)),
      ChangeNotifierProvider(
          create: (_) => BookingProvider(DatabaseService.instance)),
      ChangeNotifierProvider(create: (_) => LocaleProvider()),
      ChangeNotifierProvider(create: (_) => MembershipProvider())
    ], child: MaterialApp(home: HomeTab(onNavigate: (_) {}))));
    await tester.pumpAndSettle();
    expect(find.text('Fan Passport'), findsOneWidget);
    await admin.publish(games(admin).first, 2, 1, 'Live', 'Goal in minute 26');
    await tester.pump();
    await tester.tap(find.text('Match center'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Goal in minute 26'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Match Day'));
    await tester.pumpAndSettle();
    expect(find.text('Lineups & match details'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    admin.dispose();
  });
}
