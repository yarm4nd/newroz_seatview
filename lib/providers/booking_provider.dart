import 'dart:async';

import '../services/live.dart';

import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../core/exceptions.dart';
import '../models/league_match.dart';
import '../models/seat.dart';
import '../models/ticket.dart';
import '../services/database_service.dart';

/// Holds the booking state: sold seats of the current match, the current
/// selection and all tickets.
class BookingProvider extends ChangeNotifier {
  BookingProvider(this._db);

  final DatabaseService _db;

  Timer? _timer;
  DateTime? _end;
  bool busy = false, offline = false, _polling = false;
  int _revision = 0;
  Set<String> held = {}, sold = {};
  int get seconds => _end == null
      ? 0
      : ((_end!.difference(DateTime.now()).inMilliseconds + 999) ~/ 1000)
            .clamp(0, 600)
            .toInt();
  void _tick(Timer timer) {
    if (_selected.isNotEmpty && !busy) {
      if (seconds == 0) {
        _selected.clear();
        _end = null;
        _revision++;
      }
      notifyListeners();
    }
    if (Live.enabled && timer.tick.isEven && !busy && !_polling) _poll();
  }

  Future<void> _poll() async {
    if (_match == null) return;
    _polling = true;
    final rev = _revision;
    try {
      final r = await Live.call('state', {'match': _match!.id});
      if (rev == _revision) {
        _apply(r);
        notifyListeners();
      }
    } catch (_) {
      if (rev == _revision) {
        offline = true;
        notifyListeners();
      }
    } finally {
      _polling = false;
    }
  }

  void _apply(Map r) {
    offline = false;
    held = Set<String>.from(r['held']);
    sold = Set<String>.from(r['sold']);
    _rebuildBooked();
    if (r['left'] == 0) {
      _selected.clear();
      _end = null;
    } else {
      _end = DateTime.now().add(Duration(milliseconds: r['left']));
    }
  }

  @override
  void dispose() {
    _revision++;
    _timer?.cancel();
    super.dispose();
  }

  bool _isLoading = false;
  String? _error;
  List<Ticket> _tickets = const [];
  LeagueMatch? _match;

  /// Seat keys already sold for [_match].
  Set<String> _bookedKeys = <String>{};
  final Map<String, Seat> _selected = <String, Seat>{};

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<Ticket> get tickets => List.unmodifiable(_tickets);

  /// The match whose seats are shown and booked right now.
  LeagueMatch? get currentMatch => _match;

  /// Selected seats, ordered by section, row and number.
  List<Seat> get selectedSeats {
    final seats = _selected.values.toList()
      ..sort((a, b) {
        final bySection = a.sectionId.compareTo(b.sectionId);
        if (bySection != 0) return bySection;
        final byRow = a.row.compareTo(b.row);
        return byRow != 0 ? byRow : a.number.compareTo(b.number);
      });
    return seats;
  }

  int get selectedCount => _selected.length;

  int get totalPrice =>
      _selected.values.fold(0, (sum, seat) => sum + seat.section.price);

  Future<void> init() async {
    await _run(_reload);
  }

  /// Switches to [match]. The selection is cleared when the match changes.
  void selectMatch(LeagueMatch match) {
    if (_match?.id == match.id) return;
    if (_selected.isNotEmpty) clearSelection();
    _revision++;
    held = {};
    sold = {};
    _end = null;
    _match = match;
    _timer ??= Timer.periodic(const Duration(seconds: 1), _tick);
    if (Live.enabled) _poll();
    _selected.clear();
    _rebuildBooked();
    notifyListeners();
  }

  /// All seats of [section] with their current status.
  List<Seat> seatsFor(StadiumSection section) {
    return [
      for (var row = 1; row <= section.rows; row++)
        for (var number = 1; number <= section.seatsPerRow; number++)
          _seatAt(section.id, row, number),
    ];
  }

  int availableCount(StadiumSection section) {
    final prefix = '${section.id}-';
    final booked = {
      ...held,
      ..._bookedKeys,
    }.where((key) => key.startsWith(prefix)).length;
    return section.capacity - booked;
  }

  int selectedCountIn(StadiumSection section) =>
      _selected.values.where((seat) => seat.sectionId == section.id).length;

  /// Selects or unselects [seat].
  ///
  /// Returns `false` when the seat can't be selected (already sold, or the
  /// per-order limit was reached).

  Future<bool> toggleSeat(Seat seat) => change([seat]);
  Future<bool> change(List<Seat> seats) async {
    if (busy || _match == null) return false;
    final next = {..._selected};
    for (final seat in seats) {
      if (_bookedKeys.contains(seat.key) || held.contains(seat.key))
        return false;
      if (next.remove(seat.key) == null)
        next[seat.key] = seat.copyWith(status: SeatStatus.selected);
    }
    if (next.length > AppConstants.maxSeatsPerBooking) return false;
    return _replace(next);
  }

  Future<bool> _replace(Map<String, Seat> next) async {
    if (busy) return false;
    busy = true;
    final rev = ++_revision;
    try {
      if (Live.enabled) {
        final r = await Live.call('hold', {
          'match': _match!.id,
          'keys': next.keys.toList(),
        });
        if (rev != _revision) return false;
        _apply(r);
      } else {
        _end ??= DateTime.now().add(const Duration(minutes: 10));
      }
      _selected
        ..clear()
        ..addAll(next);
      if (next.isEmpty) _end = null;
      return true;
    } catch (e) {
      offline = e is! SeatAlreadyBookedException;
      return false;
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void removeSelected(String key) {
    _replace({..._selected}..remove(key));
  }

  void clearSelection() {
    _replace({});
  }

  /// Saves the current selection as tickets for the current match.
  ///
  /// Throws [SeatAlreadyBookedException] if a seat was taken meanwhile.
  Future<List<Ticket>> confirmBooking({
    required String name,
    required String phone,
  }) async {
    final match = _match;
    if (match == null || _selected.isEmpty || busy || seconds == 0)
      throw const SeatAlreadyBookedException();

    final now = DateTime.now();
    if (!match.kickoff.isAfter(now)) {
      throw StateError('The match has already started.');
    }

    final seats = selectedSeats;

    final newTickets = [
      for (var i = 0; i < seats.length; i++)
        Ticket(
          code: 'NZ-${Live.token()}',
          matchId: match.id,
          matchTitle: '${match.home} vs ${match.away}',
          kickoff: match.kickoff,
          sectionId: seats[i].sectionId,
          row: seats[i].row,
          seatNumber: seats[i].number,
          price: seats[i].section.price,
          holderName: name.trim(),
          phone: phone.replaceAll(RegExp(r'[\s-]'), ''),
          createdAt: now,
        ),
    ];

    busy = true;
    _revision++;
    try {
      if (Live.enabled) {
        final r = await Live.call('book', {
          'match': match.id,
          'tickets': newTickets.map((t) => t.toMap()).toList(),
        });
        _apply(r);
        _tickets = [...newTickets, ..._tickets];
      } else {
        await _db.insertTickets(newTickets);
      }
    } on SeatAlreadyBookedException {
      await _reload();
      _selected.removeWhere((key, _) => _bookedKeys.contains(key));
      notifyListeners();
      rethrow;
    } finally {
      busy = false;
    }

    _selected.clear();
    _end = null;
    try {
      await _reload();
    } catch (_) {
      offline = true;
    }
    notifyListeners();
    return newTickets;
  }

  /// Cancels [ticket] and frees its seat.
  ///
  /// A customer can cancel only before kickoff; the admin ([asAdmin]) can
  /// always cancel. Returns `false` when the cancellation is not allowed.
  Future<bool> cancelTicket(Ticket ticket, {bool asAdmin = false}) async {
    final id = ticket.id;
    if (id == null) return false;
    if (!asAdmin && !ticket.canCancel) return false;

    await _run(() async {
      if (Live.enabled) {
        await Live.call('cancel', {'code': ticket.code});
        sold.remove(ticket.seatKey);
      } else {
        if (await _db.getCheckIn(ticket.code) != null)
          throw StateError('Already used');
        await _db.deleteTicket(id);
      }
      await _reload();
    });
    return _error == null;
  }

  Seat _seatAt(String sectionId, int row, int number) {
    final key = Seat.buildKey(sectionId, row, number);
    final selected = _selected[key];
    if (selected != null) return selected;
    return Seat(
      sectionId: sectionId,
      row: row,
      number: number,
      status: held.contains(key)
          ? SeatStatus.held
          : _bookedKeys.contains(key)
          ? SeatStatus.booked
          : SeatStatus.available,
    );
  }

  void _rebuildBooked() {
    if (Live.enabled) {
      _bookedKeys = {...sold};
      return;
    }
    final matchId = _match?.id;
    _bookedKeys = matchId == null
        ? <String>{}
        : _tickets
              .where((ticket) => ticket.matchId == matchId)
              .map((ticket) => ticket.seatKey)
              .toSet();
  }

  Future<void> _reload() async {
    _tickets = Live.enabled
        ? ((await Live.call('mine'))['tickets'] as List)
              .map((t) => Ticket.fromMap(t))
              .toList()
        : await _db.getTickets();
    _rebuildBooked();
  }

  Future<void> _run(Future<void> Function() action) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await action();
    } catch (error) {
      _error = 'Something went wrong. Please try again.';
      debugPrint('BookingProvider error: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
