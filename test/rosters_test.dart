import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:newroz_seatview/data/squad.dart';
import 'package:newroz_seatview/data/iraq_league_fixtures.dart';
import 'package:newroz_seatview/data/team_lineups.dart';
import 'package:newroz_seatview/providers/locale_provider.dart';
import 'package:newroz_seatview/providers/admin_provider.dart';
import 'package:newroz_seatview/screens/squad_screen.dart';
import 'package:newroz_seatview/screens/match_detail_screen.dart';
import 'package:newroz_seatview/widgets/player_avatar.dart';

void main() {
  test('All fixture clubs have a roster, crest and sample XI', () {
    final clubs = {
      for (final m in IraqLeagueFixtures.all) ...[m.home, m.away]
    };
    expect(clubs.length, 20);
    for (final t in clubs) {
      expect(SquadData.crests[t], isNotNull, reason: t);
      expect(TeamLineupsData.forTeam(t).players.length, 11, reason: t);
    }
  });
  testWidgets('Squad picker, profile and pitch', (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final admin = AdminProvider();
    Widget page(Widget child) => MultiProvider(providers: [
          ChangeNotifierProvider(create: (_) => LocaleProvider()),
          ChangeNotifierProvider.value(value: admin)
        ], child: MaterialApp(home: child));
    await tester.pumpWidget(page(const SquadScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(PlayerAvatar), findsWidgets);
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    expect(find.text('Wali Karim'), findsWidgets);
    Navigator.pop(tester.element(find.byType(SquadScreen)));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Duhok').last);
    await tester.pumpAndSettle();
    expect(find.text(SquadData.rosters['Duhok']!.first.name), findsOneWidget);
    await tester.pumpWidget(page(MatchDetailScreen(
        match: IraqLeagueFixtures.all.firstWhere((m) => m.involvesNewroz))));
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox());
    admin.dispose();
  });
}
