import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/exceptions.dart';

class Live {
  static const url = String.fromEnvironment('NEWROZ_URL');
  static const enabled = url != '';
  static final _random = Random.secure();
  static String token() => List.generate(
        16,
        (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
      ).join().toUpperCase();
  static final _session = token();
  static final _owner = _load();
  static String staff = '';
  static Future<String> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('liveOwner');
    if (saved != null) return saved;
    final value = token();
    if (!await prefs.setString('liveOwner', value))
      throw StateError('Storage unavailable');
    return value;
  }

  static Future<Map<String, dynamic>> call(
    String action, [
    Map<String, dynamic> data = const {},
  ]) async {
    final res = await http
        .post(
          Uri.parse('$url/$action'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            ...data,
            'owner': await _owner,
            'session': _session,
            if (action == 'publish' || action == 'stats' || action == 'scan')
              'staff': staff,
          }),
        )
        .timeout(const Duration(seconds: 7));
    if (res.statusCode == 409) throw const SeatAlreadyBookedException();
    if (res.statusCode != 200)
      throw StateError('Service error ${res.statusCode}');
    return jsonDecode(utf8.decode(res.bodyBytes));
  }

  static Future<DateTime?> used(String code) async {
    for (final t in (await call('mine'))['tickets']) {
      if (t['code'] == code && t['used'] != null)
        return DateTime.fromMillisecondsSinceEpoch(t['used']);
    }
    return null;
  }
}
