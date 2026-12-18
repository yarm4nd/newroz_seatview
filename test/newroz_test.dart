import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:newroz_seatview/models/league_match.dart';
import 'package:newroz_seatview/models/seat.dart';
import 'package:newroz_seatview/providers/booking_provider.dart';
import 'package:newroz_seatview/services/database_service.dart';
import 'package:newroz_seatview/screens/seats_screen.dart';
import 'package:newroz_seatview/screens/preview_screen.dart';
import 'package:newroz_seatview/widgets/stadium_3d_view.dart';

void main() {
  testWidgets('Group booking, view and release', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final b = BookingProvider(DatabaseService.instance);
    b.selectMatch(LeagueMatch(
        home: 'Newroz',
        away: 'Visitors',
        kickoff: DateTime.now().add(const Duration(days: 1))));
    Widget app(Widget page) =>
        ChangeNotifierProvider.value(value: b, child: MaterialApp(home: page));
    await tester
        .pumpWidget(app(SeatsScreen(section: StadiumSection.byId('A'))));
    await tester.tap(find.widgetWithText(TextButton, '3'));
    await tester.pumpAndSettle();
    expect(b.selectedCount, 3);
    expect(b.selectedSeats.last.number - b.selectedSeats.first.number, 2);
    expect(b.seconds, inInclusiveRange(598, 600));
    await tester.pumpWidget(app(const PreviewScreen()));
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(SeatView), findsOneWidget);
    await tester.drag(find.byType(SeatView), const Offset(320, 10));
    await tester.pumpAndSettle();
    b.clearSelection();
    await tester.pump();
    expect(b.selectedCount, 0);
    b.dispose();
  });
}
