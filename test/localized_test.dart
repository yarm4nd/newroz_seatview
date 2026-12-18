import 'package:newroz_seatview/screens/shop_screen.dart';
import 'package:newroz_seatview/providers/cart_provider.dart';
import 'package:newroz_seatview/widgets/product_art.dart';
import 'package:newroz_seatview/data/shop_products.dart';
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

void main() {
  for (final lang in [AppLanguage.kurdish, AppLanguage.arabic]) {
    testWidgets('Shop and hub in ${lang.code}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final admin = AdminProvider();
      final locale = LocaleProvider();
      await locale.setLanguage(lang);
      Widget page(Widget child) => MultiProvider(
              providers: [
                ChangeNotifierProvider.value(value: admin),
                ChangeNotifierProvider(
                    create: (_) => AuthProvider(DatabaseService.instance)),
                ChangeNotifierProvider(
                    create: (_) => BookingProvider(DatabaseService.instance)),
                ChangeNotifierProvider.value(value: locale),
                ChangeNotifierProvider(create: (_) => CartProvider()),
                ChangeNotifierProvider(create: (_) => MembershipProvider())
              ],
              child: MaterialApp(
                  builder: (c, w) => Directionality(
                      textDirection: TextDirection.rtl, child: w!),
                  home: child));
      await tester.pumpWidget(page(HomeTab(onNavigate: (_) {})));
      await tester.pumpAndSettle();

      expect(
          find.text(
              lang == AppLanguage.kurdish ? 'پاسپۆرتی هاندەر' : 'جواز المشجع'),
          findsOneWidget);
      await tester.tap(find.text(
          lang == AppLanguage.kurdish ? 'ناوەندی یاری' : 'مركز المباراة'));
      await tester.pumpAndSettle();
      expect(
          find.text(lang == AppLanguage.kurdish
              ? 'ڕووداوەکانی یاری'
              : 'أحداث المباراة'),
          findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pumpWidget(page(const ShopScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(ProductArt), findsWidgets);
      for (final p in ShopProducts.all) {
        expect(ProductArt.cells.containsKey(p.id), true);
      }
      await tester.pumpWidget(const SizedBox());
      admin.dispose();
    });
  }
}
