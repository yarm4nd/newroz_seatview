import 'package:flutter/foundation.dart';

import 'seat.dart';

/// A purchased ticket for one seat of one match.
@immutable
class Ticket {
  const Ticket({
    required this.code,
    required this.matchId,
    required this.matchTitle,
    required this.kickoff,
    required this.sectionId,
    required this.row,
    required this.seatNumber,
    required this.price,
    required this.holderName,
    required this.phone,
    required this.createdAt,
    this.id,
  });

  final int? id;
  final String code;

  /// See `LeagueMatch.id`.
  final String matchId;

  /// For example "Newroz vs Al Karma".
  final String matchTitle;
  final DateTime kickoff;

  final String sectionId;
  final int row;
  final int seatNumber;
  final int price;
  final String holderName;
  final String phone;
  final DateTime createdAt;

  /// Seat key inside one match (see [Seat.buildKey]).
  String get seatKey => Seat.buildKey(sectionId, row, seatNumber);

  StadiumSection get section => StadiumSection.byId(sectionId);

  /// A customer can cancel only until the match starts.
  bool get canCancel => DateTime.now().isBefore(kickoff);

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'code': code,
        'match_id': matchId,
        'match_title': matchTitle,
        'kickoff': kickoff.millisecondsSinceEpoch,
        'section_id': sectionId,
        'seat_row': row,
        'seat_number': seatNumber,
        'price': price,
        'holder_name': holderName,
        'phone': phone,
        'created_at': createdAt.millisecondsSinceEpoch,
      };

  factory Ticket.fromMap(Map<String, Object?> map) => Ticket(
        id: map['id'] as int?,
        code: map['code']! as String,
        matchId: map['match_id']! as String,
        matchTitle: map['match_title']! as String,
        kickoff: DateTime.fromMillisecondsSinceEpoch(map['kickoff']! as int),
        sectionId: map['section_id']! as String,
        row: map['seat_row']! as int,
        seatNumber: map['seat_number']! as int,
        price: map['price']! as int,
        holderName: map['holder_name']! as String,
        phone: map['phone']! as String,
        createdAt:
            DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
      );
}
