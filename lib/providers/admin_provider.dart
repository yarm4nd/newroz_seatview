import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../data/iraq_league_fixtures.dart';
import '../data/news.dart';
import '../data/shop_products.dart';
import '../models/league_match.dart';
import '../models/news_item.dart';
import '../models/product.dart';

class NewsComment {
  const NewsComment({required this.author, required this.text, required this.time});
  final String author;
  final String text;
  final DateTime time;
}

class AdminProvider extends ChangeNotifier {
  AdminProvider() {
    _matches.insert(
      0,
      LeagueMatch(
        home: 'Newroz',
        away: 'Shorta Baghdad',
        kickoff: DateTime.now().add(const Duration(minutes: 5)),
        timeConfirmed: true,
      ),
    );
  }

  final List<LeagueMatch> _matches = List<LeagueMatch>.of(IraqLeagueFixtures.all);
  final List<Product> _products = List<Product>.of(ShopProducts.all);
  final List<NewsItem> _news = List<NewsItem>.of(NewsData.all);
  final Map<String, String> _scores = {};
  final Map<String, Uint8List> _newsImages = {};
  final Set<String> _likedNewsIds = {};
  final Map<String, int> _extraLikes = {};
  final Map<String, List<NewsComment>> _comments = {};
  int _shopRevenue = 0;
  int _shopOrders = 0;

  List<LeagueMatch> get matches => List.unmodifiable(_matches);
  List<Product> get products => List.unmodifiable(_products);
  List<NewsItem> get news => List.unmodifiable(_news);
  int get shopRevenue => _shopRevenue;
  int get shopOrders => _shopOrders;

  String matchKey(LeagueMatch m) => '${m.home}_${m.away}_${m.kickoff.millisecondsSinceEpoch}';
  String? scoreFor(LeagueMatch m) => _scores[matchKey(m)];

  void setScore(LeagueMatch m, int homeGoals, int awayGoals) {
    _scores[matchKey(m)] = '$homeGoals - $awayGoals';
    notifyListeners();
  }

  void addMatch({required String home, required String away, required DateTime kickoff, bool timeConfirmed = true}) {
    _matches.insert(0, LeagueMatch(home: home, away: away, kickoff: kickoff, timeConfirmed: timeConfirmed));
    notifyListeners();
  }

  void addProduct({required String name, required ProductCategory category, required int price, required String description}) {
    _products.insert(
      0,
      Product(
        id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: name,
        category: category,
        price: price,
        description: description,
        color: const Color(0xFFC8102E),
        icon: Icons.checkroom,
        sizes: const ['S', 'M', 'L', 'XL'],
      ),
    );
    notifyListeners();
  }

  void recordShopOrder(int amount) {
    _shopRevenue += amount;
    _shopOrders += 1;
    notifyListeners();
  }

  Uint8List? imageForNews(String id) => _newsImages[id];
  bool isNewsLiked(String id) => _likedNewsIds.contains(id);
  int likesForNews(String id) => 24 + (id.hashCode.abs() % 60) + (_extraLikes[id] ?? 0);
  List<NewsComment> commentsForNews(String id) => List.unmodifiable(_comments[id] ?? const []);

  void toggleNewsLike(String id) {
    if (_likedNewsIds.contains(id)) {
      _likedNewsIds.remove(id);
      _extraLikes[id] = (_extraLikes[id] ?? 1) - 1;
    } else {
      _likedNewsIds.add(id);
      _extraLikes[id] = (_extraLikes[id] ?? 0) + 1;
    }
    notifyListeners();
  }

  void addNewsComment(String id, String author, String text) {
    if (text.trim().isEmpty) return;
    _comments.putIfAbsent(id, () => []).add(NewsComment(author: author, text: text.trim(), time: DateTime.now()));
    notifyListeners();
  }

  void addNews({required String tag, required String title, required String summary, required String body, Uint8List? imageBytes}) {
    final id = 'news_${DateTime.now().millisecondsSinceEpoch}';
    if (imageBytes != null) _newsImages[id] = imageBytes;
    _news.insert(0, NewsItem(id: id, tag: tag, title: title, summary: summary, body: body, date: DateTime.now()));
    notifyListeners();
  }
}
