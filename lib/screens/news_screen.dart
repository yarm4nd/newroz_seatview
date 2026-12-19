import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_strings.dart';
import '../core/theme.dart';
import '../core/translator.dart';
import '../models/news_item.dart';
import '../providers/admin_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/locale_provider.dart';
import '../widgets/team_crest.dart';

final DateFormat _dateFormat = DateFormat('d MMM y');

String _trNews(AppLanguage lang, String en, String ku, String ar) {
  if (lang == AppLanguage.kurdish) return ku;
  if (lang == AppLanguage.arabic) return ar;
  return en;
}

String _newsPhotoUrl(NewsItem item) {
  final t = '${item.tag} ${item.title}'.toLowerCase();
  if (t.contains('shop') || t.contains('kit') || t.contains('jersey')) {
    return 'assets/products/newroz_catalog.png';
  }
  if (t.contains('ticket') || t.contains('stadium') || t.contains('karma')) {
    return 'assets/news/supporters.png';
  }
  return 'assets/news/supporters.png';
}

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LocaleProvider>().language;
    final admin = context.watch<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.of(lang, 'news'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [for (final item in admin.news) NewsCard(item: item)],
          ),
        ),
      ),
    );
  }
}

class NewsCard extends StatelessWidget {
  const NewsCard({super.key, required this.item});
  final NewsItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    final admin = context.watch<AdminProvider>();
    final img = admin.imageForNews(item.id);
    final liked = admin.isNewsLiked(item.id);
    final likes = admin.likesForNews(item.id);
    final comments = admin.commentsForNews(item.id);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (ctx) => NewsDetailScreen(item: item)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 185,
              child: img != null
                  ? Image.memory(img, fit: BoxFit.cover)
                  : Image.asset(
                      _newsPhotoUrl(item),
                      fit: BoxFit.cover,
                      errorBuilder: (ctx, err, stack) => Container(
                        color: const Color(0xFF8B0018),
                        child: const Center(child: TeamCrest(name: 'Newroz', size: 54)),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Text(Tr.text(lang, item.tag).toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: AppColors.emerald, fontWeight: FontWeight.w800)),
                    const Spacer(),
                    Text(Tr.text(lang, _dateFormat.format(item.date)), style: theme.textTheme.labelSmall),
                  ]),
                  const SizedBox(height: 6),
                  Text(Tr.text(lang, item.title), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(Tr.text(lang, item.summary), style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Wrap(
                children: [
                  TextButton.icon(
                    onPressed: () => admin.toggleNewsLike(item.id),
                    icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: liked ? AppColors.emerald : theme.colorScheme.onSurfaceVariant, size: 20),
                    label: Text('$likes ${_trNews(lang, 'Like', '\u0628\u06D5\u062F\u06B5\u0628\u0648\u0648\u0646', '\u0625\u0639\u062C\u0627\u0628')}', style: TextStyle(color: liked ? AppColors.emerald : null, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (ctx) => NewsDetailScreen(item: item)),
                    ),
                    icon: const Icon(Icons.chat_bubble_outline, size: 19),
                    label: Text('${comments.length} ${_trNews(lang, 'Comment', '\u06A9\u06C6\u0645\u06CE\u0646\u062A', '\u062A\u0639\u0644\u064A\u0642')}', style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NewsDetailScreen extends StatefulWidget {
  const NewsDetailScreen({super.key, required this.item});
  final NewsItem item;

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  final _commentCtrl = TextEditingController();

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lang = context.watch<LocaleProvider>().language;
    final admin = context.watch<AdminProvider>();
    final auth = context.watch<AuthProvider>();
    final item = widget.item;
    final img = admin.imageForNews(item.id);
    final liked = admin.isNewsLiked(item.id);
    final likes = admin.likesForNews(item.id);
    final comments = admin.commentsForNews(item.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(Tr.text(lang, item.tag)),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.arrow_back, size: 18, color: AppColors.emerald),
            label: Text(
              _trNews(lang, 'Back', '\u06AF\u06D5\u0695\u0627\u0646\u06D5\u0648\u06D5', '\u0631\u062C\u0648\u0639'),
              style: const TextStyle(color: AppColors.emerald, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: img != null
                            ? Image.memory(img, height: 220, width: double.infinity, fit: BoxFit.cover)
                            : Image.asset(
                                _newsPhotoUrl(item),
                                height: 220,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (ctx, err, stack) => Container(
                                  height: 180,
                                  color: const Color(0xFF8B0018),
                                  child: const Center(child: TeamCrest(name: 'Newroz', size: 68)),
                                ),
                              ),
                      ),
                      const SizedBox(height: 16),
                      Text(Tr.text(lang, item.title), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(Tr.text(lang, _dateFormat.format(item.date)), style: theme.textTheme.labelMedium),
                      const SizedBox(height: 14),
                      Text(Tr.text(lang, item.body), style: theme.textTheme.bodyLarge?.copyWith(height: 1.5)),
                      const Divider(height: 28),
                      Row(
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () => admin.toggleNewsLike(item.id),
                            icon: Icon(liked ? Icons.favorite : Icons.favorite_border, color: AppColors.emerald),
                            label: Text('$likes ${_trNews(lang, 'Likes', '\u0628\u06D5\u062F\u06B5\u0628\u0648\u0648\u0646', '\u0625\u0639\u062C\u0627\u0628')}'),
                          ),
                          const SizedBox(width: 12),
                          Text('${comments.length} ${_trNews(lang, 'Comments', '\u06A9\u06C6\u0645\u06CE\u0646\u062A', '\u062A\u0639\u0644\u064A\u0642\u0627\u062A')}', style: const TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (final c in comments)
                        Card(
                          elevation: 0,
                          margin: const EdgeInsets.only(bottom: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14), side: BorderSide(color: theme.colorScheme.outlineVariant)),
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: AppColors.emerald, child: Icon(Icons.person, color: Colors.white, size: 18)),
                            title: Text(c.author, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                            subtitle: Text(c.text),
                            trailing: Text(DateFormat('HH:mm').format(c.time), style: theme.textTheme.labelSmall),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _commentCtrl,
                          decoration: InputDecoration(
                            hintText: _trNews(lang, 'Write a comment...', '\u06A9\u06C6\u0645\u06CE\u0646\u062A\u06CE\u06A9 \u0628\u0646\u0648\u0648\u0633\u06D5...', '\u0627\u0643\u062A\u0628 \u062A\u0639\u0644\u064A\u0642\u0627\u064B...'),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        style: IconButton.styleFrom(backgroundColor: AppColors.emerald),
                        onPressed: () {
                          final userName = (auth.user?.name ?? '').trim();
                          admin.addNewsComment(item.id, userName.isEmpty ? 'Newroz Fan' : userName, _commentCtrl.text);
                          _commentCtrl.clear();
                        },
                        icon: const Icon(Icons.send, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
