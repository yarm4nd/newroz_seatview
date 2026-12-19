import '../data/squad.dart';
import 'dart:async';
import '../services/live.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/iraq_league_fixtures.dart';
import '../data/news.dart';
import '../data/shop_products.dart';
import '../models/league_match.dart';
import '../models/news_item.dart';
import '../models/product.dart';

class NewsComment {
  const NewsComment(
      {required this.author, required this.text, required this.time});
  final String author;
  final String text;
  final DateTime time;

  Map<String, dynamic> toJson() =>
      {'author': author, 'text': text, 'time': time.toIso8601String()};
  factory NewsComment.fromJson(Map<String, dynamic> m) => NewsComment(
        author: (m['author'] ?? '') as String,
        text: (m['text'] ?? '') as String,
        time: DateTime.tryParse((m['time'] ?? '') as String) ?? DateTime.now(),
      );
}

class StandingRow {
  StandingRow(
      {required this.team,
      this.played = 0,
      this.won = 0,
      this.drawn = 0,
      this.lost = 0,
      this.gf = 0,
      this.ga = 0});
  final String team;
  int played;
  int won;
  int drawn;
  int lost;
  int gf;
  int ga;
  int get gd => gf - ga;
  int get points => (won * 3) + drawn;
}

class AdminProvider extends ChangeNotifier {
  AdminProvider() {
    if (!Live.enabled &&
        !_matches.any((m) =>
            m.involvesNewroz &&
            m.day ==
                DateTime.now().copyWith(
                    hour: 0,
                    minute: 0,
                    second: 0,
                    millisecond: 0,
                    microsecond: 0)))
      _matches.insert(
        0,
        LeagueMatch(
          home: 'Newroz',
          away: 'Shorta Baghdad (demo)',
          kickoff: DateTime.now().add(const Duration(minutes: 5)),
          timeConfirmed: true,
        ),
      );
    _loadPersisted().then((_) {
      if (Live.enabled && !_closed) {
        refreshFeed();
        _timer =
            Timer.periodic(const Duration(seconds: 5), (_) => refreshFeed());
      }
    });
  }
  Timer? _timer;
  bool _closed = false, fetching = false, feedError = false;
  List<Map<String, dynamic>> feed = [];
  String phase(LeagueMatch m) =>
      feed.where((e) => e['match'] == m.id).firstOrNull?['phase'] ?? '';
  @override
  void dispose() {
    _closed = true;
    _timer?.cancel();
    super.dispose();
  }

  Future<void> refreshFeed() async {
    if (!Live.enabled || fetching) return;
    fetching = true;
    try {
      final data = await Live.call('feed');
      if (_closed) return;
      final items = List<Map<String, dynamic>>.from(data['items']);
      if (!feedError && items.firstOrNull?['id'] == feed.firstOrNull?['id'])
        return;
      feedError = false;
      feed = items;
      for (final e in feed.reversed) {
        final m = _matches.where((v) => v.id == e['match']).firstOrNull ??
            LeagueMatch(
                home: e['home'],
                away: e['away'],
                kickoff: DateTime.fromMillisecondsSinceEpoch(e['kickoff']));
        if (!_matches.contains(m)) _matches.add(m);
        _scores[matchKey(m)] = "${e['h']} - ${e['a']}";
      }
      notifyListeners();
    } catch (_) {
      if (!_closed) {
        feedError = true;
        notifyListeners();
      }
    } finally {
      fetching = false;
    }
  }

  Future<void> publish(
      LeagueMatch m, int h, int a, String phase, String note) async {
    final item = {
      'home': m.home,
      'away': m.away,
      'match': m.id,
      'kickoff': m.kickoff.millisecondsSinceEpoch,
      'phase': phase,
      'note': note,
      'h': h,
      'a': a,
      'time': DateTime.now().millisecondsSinceEpoch
    };
    if (Live.enabled) {
      await Live.call('publish', item);
      await refreshFeed();
      return;
    }
    feed = [item, ...feed].take(100).toList();
    setScore(m, h, a, scorerNote: note);
    await (await SharedPreferences.getInstance())
        .setString('clubFeed', jsonEncode(feed));
  }

  final List<LeagueMatch> _matches =
      List<LeagueMatch>.of(IraqLeagueFixtures.all);
  final List<Product> _products = List<Product>.of(ShopProducts.all);
  final List<NewsItem> _news = List<NewsItem>.of(NewsData.all);
  final Map<String, String> _scores = {};
  final Map<String, List<String>> _goalEvents = {};
  final Set<String> _reminders = {};
  final Map<String, Uint8List> _newsImages = {};
  final Set<String> _likedNewsIds = {};
  final Map<String, int> _extraLikes = {};
  final Map<String, List<NewsComment>> _comments = {};
  int _shopRevenue = 0;
  int _shopOrders = 0;

  // Items added in admin, kept as plain maps so they can be saved as JSON.
  final List<Map<String, dynamic>> _customMatches = [];
  final List<Map<String, dynamic>> _customProducts = [];
  final List<Map<String, dynamic>> _customNews = [];

  List<LeagueMatch> get matches => List.unmodifiable(_matches);
  List<Product> get products => List.unmodifiable(_products);
  List<NewsItem> get news => List.unmodifiable(_news);
  int get shopRevenue => _shopRevenue;
  int get shopOrders => _shopOrders;

  String matchKey(LeagueMatch m) =>
      '${m.home}_${m.away}_${m.kickoff.day}_${m.kickoff.month}';
  String? scoreFor(LeagueMatch m) => _scores[matchKey(m)];
  List<String> goalsFor(LeagueMatch m) =>
      List.unmodifiable(_goalEvents[matchKey(m)] ?? const []);
  bool hasReminder(LeagueMatch m) => _reminders.contains(matchKey(m));

  void toggleReminder(LeagueMatch m) {
    final k = matchKey(m);
    if (_reminders.contains(k)) {
      _reminders.remove(k);
    } else {
      _reminders.add(k);
    }
    notifyListeners();
    _savePersisted();
  }

  void setScore(LeagueMatch m, int homeGoals, int awayGoals,
      {String? scorerNote}) {
    final k = matchKey(m);
    _scores[k] = '$homeGoals - $awayGoals';
    if (scorerNote != null && scorerNote.trim().isNotEmpty) {
      _goalEvents.putIfAbsent(k, () => []).add(scorerNote.trim());
    }
    notifyListeners();
    _savePersisted();
  }

  void addMatch(
      {required String home,
      required String away,
      required DateTime kickoff,
      bool timeConfirmed = true}) {
    final json = <String, dynamic>{
      'home': home,
      'away': away,
      'kickoff': kickoff.toIso8601String(),
      'timeConfirmed': timeConfirmed,
    };
    _customMatches.insert(0, json);
    _matches.insert(0, _matchFromJson(json));
    notifyListeners();
    _saveAdded();
  }

  void addProduct(
      {required String name,
      required ProductCategory category,
      required int price,
      required String description,String? photo}) {
    final json = <String, dynamic>{
      'id': 'custom_${DateTime.now().millisecondsSinceEpoch}',
      'name': name,
      'category': category.name,
      'price': price,
      'description': description,'photo':photo,
    };
    _customProducts.insert(0, json);
    _products.insert(0, _productFromJson(json));
    notifyListeners();
    _saveAdded();
  }

  void recordShopOrder(int amount) {
    _shopRevenue += amount;
    _shopOrders += 1;
    notifyListeners();
    _saveAdded();
  }

  Uint8List? imageForNews(String id) => _newsImages[id];
  bool isNewsLiked(String id) => _likedNewsIds.contains(id);
  int likesForNews(String id) =>
      24 + (id.hashCode.abs() % 60) + (_extraLikes[id] ?? 0);
  List<NewsComment> commentsForNews(String id) =>
      List.unmodifiable(_comments[id] ?? const []);

  void toggleNewsLike(String id) {
    if (_likedNewsIds.contains(id)) {
      _likedNewsIds.remove(id);
      _extraLikes[id] = (_extraLikes[id] ?? 1) - 1;
    } else {
      _likedNewsIds.add(id);
      _extraLikes[id] = (_extraLikes[id] ?? 0) + 1;
    }
    notifyListeners();
    _savePersisted();
  }

  void addNewsComment(String id, String author, String text) {
    if (text.trim().isEmpty) return;
    _comments.putIfAbsent(id, () => []).add(
        NewsComment(author: author, text: text.trim(), time: DateTime.now()));
    notifyListeners();
    _savePersisted();
  }

  void addNews(
      {required String tag,
      required String title,
      required String summary,
      required String body,
      Uint8List? imageBytes}) {
    final id = 'news_${DateTime.now().millisecondsSinceEpoch}';
    if (imageBytes != null) _newsImages[id] = imageBytes;
    final json = <String, dynamic>{
      'id': id,
      'tag': tag,
      'title': title,
      'summary': summary,
      'body': body,
      'date': DateTime.now().toIso8601String(),'photo':imageBytes==null?null:base64Encode(imageBytes),
    };
    _customNews.insert(0, json);
    _news.insert(0, _newsFromJson(json));
    notifyListeners();
    _saveAdded();
  }

  List<StandingRow> get standings {
    final map = <String, StandingRow>{
      'Shorta Baghdad': StandingRow(
          team: 'Shorta Baghdad',
          played: 8,
          won: 6,
          drawn: 1,
          lost: 1,
          gf: 16,
          ga: 6),
      'Newroz': StandingRow(
          team: 'Newroz', played: 8, won: 5, drawn: 2, lost: 1, gf: 14, ga: 7),
      'Quwa Al Jawiya': StandingRow(
          team: 'Quwa Al Jawiya',
          played: 8,
          won: 5,
          drawn: 1,
          lost: 2,
          gf: 13,
          ga: 8),
      "Zawra'a Baghdad": StandingRow(
          team: "Zawra'a Baghdad",
          played: 8,
          won: 4,
          drawn: 3,
          lost: 1,
          gf: 12,
          ga: 7),
      'Zakho': StandingRow(
          team: 'Zakho', played: 8, won: 4, drawn: 2, lost: 2, gf: 11, ga: 8),
      'Erbil': StandingRow(
          team: 'Erbil', played: 8, won: 4, drawn: 1, lost: 3, gf: 11, ga: 10),
      'Duhok': StandingRow(
          team: 'Duhok', played: 8, won: 3, drawn: 3, lost: 2, gf: 9, ga: 8),
      'Talaba Baghdad': StandingRow(
          team: 'Talaba Baghdad',
          played: 8,
          won: 3,
          drawn: 2,
          lost: 3,
          gf: 10,
          ga: 10),
      'Al Karma': StandingRow(
          team: 'Al Karma',
          played: 8,
          won: 3,
          drawn: 1,
          lost: 4,
          gf: 8,
          ga: 11),
      'Najaf': StandingRow(
          team: 'Najaf', played: 8, won: 2, drawn: 3, lost: 3, gf: 7, ga: 9),
      "Mina'a Basra": StandingRow(
          team: "Mina'a Basra",
          played: 8,
          won: 2,
          drawn: 2,
          lost: 4,
          gf: 8,
          ga: 12),
      'Karbala': StandingRow(
          team: 'Karbala', played: 8, won: 1, drawn: 2, lost: 5, gf: 6, ga: 14),
    };

    map.remove('Najaf');
    for(final club in SquadData.rosters.keys){map.putIfAbsent(club,()=>StandingRow(team:club));}
    for (final m in _matches) {
      if(m.away.endsWith('(demo)')) continue;
      final sc = scoreFor(m);
      if (sc == null) continue;
      final parts =
          sc.split('-').map((e) => int.tryParse(e.trim()) ?? 0).toList();
      if (parts.length != 2) continue;
      final hg = parts.elementAt(0);
      final ag = parts.elementAt(1);
      final h = map.putIfAbsent(m.home, () => StandingRow(team: m.home));
      final a = map.putIfAbsent(m.away, () => StandingRow(team: m.away));
      h.played += 1;
      a.played += 1;
      h.gf += hg;
      h.ga += ag;
      a.gf += ag;
      a.ga += hg;
      if (hg > ag) {
        h.won += 1;
        a.lost += 1;
      } else if (ag > hg) {
        a.won += 1;
        h.lost += 1;
      } else {
        h.drawn += 1;
        a.drawn += 1;
      }
    }

    final list = map.values.toList();
    list.sort((a, b) => b.points != a.points
        ? b.points.compareTo(a.points)
        : b.gd.compareTo(a.gd));
    return list;
  }

  // ---------------------------------------------------------- JSON helpers

  LeagueMatch _matchFromJson(Map<String, dynamic> m) => LeagueMatch(
        home: m['home'] as String,
        away: m['away'] as String,
        kickoff: DateTime.parse(m['kickoff'] as String),
        timeConfirmed: m['timeConfirmed'] as bool,
      );

  Product _productFromJson(Map<String, dynamic> p) => Product(
        id: p['id'] as String,
        name: p['name'] as String,
        category: ProductCategory.values.firstWhere(
          (c) => c.name == p['category'],
          orElse: () => ProductCategory.values.first,
        ),
        price: p['price'] as int,
        description: p['description'] as String,photo:p['photo'] as String?,
        color: const Color(0xFFC8102E),
        icon: Icons.checkroom,
        sizes: const ['S', 'M', 'L', 'XL'],
      );

  NewsItem _newsFromJson(Map<String, dynamic> n) => NewsItem(
        id: n['id'] as String,
        tag: n['tag'] as String,
        title: n['title'] as String,
        summary: n['summary'] as String,
        body: n['body'] as String,
        date: DateTime.parse(n['date'] as String),
      );

  List<Map<String, dynamic>> _readList(SharedPreferences prefs, String key) {
    final raw = prefs.getString(key);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  // ---------------------------------------------------------- persistence

  Future<void> _loadPersisted() async {
    final prefs = await SharedPreferences.getInstance();

    if (!Live.enabled)
      feed = List<Map<String, dynamic>>.from(
          jsonDecode(prefs.getString('clubFeed') ?? '[]'));
    final scRaw = prefs.getString('admin_scores_v1');
    if (scRaw != null) {
      final decoded = jsonDecode(scRaw) as Map<String, dynamic>;
      decoded.forEach((k, v) => _scores[k] = v.toString());
    }
    final glRaw = prefs.getString('admin_goals_v1');
    if (glRaw != null) {
      final decoded = jsonDecode(glRaw) as Map<String, dynamic>;
      decoded.forEach((k, v) =>
          _goalEvents[k] = (v as List).map((e) => e.toString()).toList());
    }
    _likedNewsIds.addAll(prefs.getStringList('liked_news_v1') ?? const []);
    _reminders.addAll(prefs.getStringList('match_reminders_v1') ?? const []);
    final cmRaw = prefs.getString('news_comments_v1');
    if (cmRaw != null) {
      final decoded = jsonDecode(cmRaw) as Map<String, dynamic>;
      decoded.forEach((k, v) {
        _comments[k] = (v as List)
            .map((e) => NewsComment.fromJson(e as Map<String, dynamic>))
            .toList();
      });
    }

    // Items added in admin. The saved lists are newest first, so insert
    // in reverse to keep the newest at the top.
    _customMatches
      ..clear()
      ..addAll(_readList(prefs, 'admin_added_matches_v1'));
    for (final m in _customMatches.reversed) {
      _matches.insert(0, _matchFromJson(m));
    }

    _customProducts
      ..clear()
      ..addAll(_readList(prefs, 'admin_added_products_v1'));
    for (final p in _customProducts.reversed) {
      _products.insert(0, _productFromJson(p));
    }

    _customNews
      ..clear()
      ..addAll(_readList(prefs, 'admin_added_news_v1'));
    for (final n in _customNews.reversed) {
 if(n['photo']!=null)_newsImages[n['id']]=base64Decode(n['photo']);
      _news.insert(0, _newsFromJson(n));
    }

    final shopRaw = prefs.getString('admin_shop_v1');
    if (shopRaw != null) {
      final s = jsonDecode(shopRaw) as Map<String, dynamic>;
      _shopRevenue = (s['revenue'] as int?) ?? 0;
      _shopOrders = (s['orders'] as int?) ?? 0;
    }

    notifyListeners();
  }

  Future<void> _savePersisted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_scores_v1', jsonEncode(_scores));
    await prefs.setString('admin_goals_v1', jsonEncode(_goalEvents));
    await prefs.setStringList('liked_news_v1', _likedNewsIds.toList());
    await prefs.setStringList('match_reminders_v1', _reminders.toList());
    final cmMap = <String, dynamic>{};
    _comments.forEach((k, v) => cmMap[k] = v.map((c) => c.toJson()).toList());
    await prefs.setString('news_comments_v1', jsonEncode(cmMap));
  }

  Future<void> _saveAdded() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_added_matches_v1', jsonEncode(_customMatches));
    await prefs.setString(
        'admin_added_products_v1', jsonEncode(_customProducts));
    await prefs.setString('admin_added_news_v1', jsonEncode(_customNews));
    await prefs.setString(
      'admin_shop_v1',
      jsonEncode({'revenue': _shopRevenue, 'orders': _shopOrders}),
    );
  }
}
