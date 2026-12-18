import 'package:flutter_test/flutter_test.dart';
import 'package:newroz_seatview/models/league_match.dart';
import 'package:newroz_seatview/models/seat.dart';
import 'package:newroz_seatview/providers/booking_provider.dart';
import 'package:newroz_seatview/services/database_service.dart';
import 'package:newroz_seatview/services/live.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Live hold, checkout and admission', () async {
    SharedPreferences.setMockInitialValues({});
    final b = BookingProvider(DatabaseService.instance);
    addTearDown(b.dispose);
    await b.init();
    expect(b.error, isNull);
    final m = LeagueMatch(
        home: 'Newroz',
        away: 'Test ${DateTime.now().microsecondsSinceEpoch}',
        kickoff: DateTime.now().add(const Duration(days: 1)));
    b.selectMatch(m);
    final seat = b.seatsFor(StadiumSection.byId('M')).first;
    expect(await b.toggleSeat(seat), true);
    expect(b.seconds, greaterThan(580));
    final ticket =
        (await b.confirmBooking(name: 'Tester', phone: '000')).single;
    expect(b.tickets.first.code, ticket.code);
    expect(b.seatsFor(seat.section).first.isBooked, true);
    Live.staff = 'demo-test';
    await Live.call('publish', {
      'home': m.home,
      'away': m.away,
      'kickoff': m.kickoff.millisecondsSinceEpoch,
      'match': m.id,
      'h': 2,
      'a': 1,
      'note': 'Goal',
      'phase': 'Live'
    });
    expect((await Live.call('feed'))['items'].first['h'], 2);
    final args = {'match': m.id, 'code': ticket.code};
    expect((await Live.call('scan', args))['used'], isNull);
    expect((await Live.call('scan', args))['used'], isNotNull);
    expect(await Live.used(ticket.code), isNotNull);
    expect((await Live.call('stats'))['rows'].first[3], 1);
  }, skip: !Live.enabled);
}
