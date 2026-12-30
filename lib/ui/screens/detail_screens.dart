import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models/content_models.dart';
import '../../services/daily_streak_service.dart';
import '../../services/streak_celebration_service.dart';
import '../widgets/editorial_widgets.dart';

/// Full distraction-free reader for Quotes, Complete Poems, Flirty Lines, and Romantic Messages.
class ContentDetailScreen extends ConsumerStatefulWidget {
  final ContentItem item;
  const ContentDetailScreen({super.key, required this.item});

  @override
  ConsumerState<ContentDetailScreen> createState() =>
      _ContentDetailScreenState();
}

class _ContentDetailScreenState extends ConsumerState<ContentDetailScreen> {
  late bool _isFav;
  late bool _isBookmarked;
  bool _distractionFree = false;
  bool _readingCompletedToday = false;

  @override
  void initState() {
    super.initState();
    _isFav = widget.item.isFavorite;
    _isBookmarked = widget.item.isBookmarked;
    ref.read(dbProvider).recordViewed(widget.item.id);
    _loadReadingCompletion();
  }

  Future<void> _loadReadingCompletion() async {
    final completed = await DailyStreakService.completedReadingToday();
    if (mounted) setState(() => _readingCompletedToday = completed);
  }

  Future<void> _completeReading() async {
    final update = await DailyStreakService.markReadingComplete();
    if (!mounted) return;
    setState(() => _readingCompletedToday = true);
    ref.read(dataRefreshProvider.notifier).bump();
    if (update.streakIncreased) {
      await StreakCelebrationService.celebrate(update.streakCount);
    } else if (update.activityJustCompleted && !update.completedToday) {
      StreakCelebrationService.showNextStep('reading');
    }
  }

  void _showTypographySheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(readerSettingsProvider);
          final notifier = ref.read(readerSettingsProvider.notifier);
          return Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reading Typography',
                  style: FlirtlyTypography.section(size: 18),
                ),
                const SizedBox(height: 16),
                Text('Font Size (${settings.fontSize.round()} pt)'),
                Slider(
                  min: 14,
                  max: 28,
                  value: settings.fontSize,
                  onChanged: (v) =>
                      notifier.update(settings.copyWith(fontSize: v)),
                ),
                Text(
                  'Line Spacing (${settings.lineHeight.toStringAsFixed(1)}x)',
                ),
                Slider(
                  min: 1.3,
                  max: 2.3,
                  value: settings.lineHeight,
                  onChanged: (v) =>
                      notifier.update(settings.copyWith(lineHeight: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Classic Serif Font'),
                  value: settings.useSerif,
                  onChanged: (v) =>
                      notifier.update(settings.copyWith(useSerif: v)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _addToCollection() async {
    final db = ref.read(dbProvider);
    final cols = await db.getCollections();
    if (!mounted) return;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              'Save to Collection',
              style: FlirtlyTypography.section(size: 18),
            ),
          ),
          ...cols.map(
            (c) => ListTile(
              leading: const Icon(Icons.folder_outlined),
              title: Text(c.name),
              subtitle: Text('${c.itemCount} items'),
              onTap: () async {
                await db.addItemToCollection(c.id, widget.item.id);
                ref.read(dataRefreshProvider.notifier).bump();
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Added to “${c.name}”')),
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final reader = ref.watch(readerSettingsProvider);
    final db = ref.read(dbProvider);
    final item = widget.item;

    return Scaffold(
      appBar: _distractionFree
          ? null
          : AppBar(
              title: Text(item.type.label),
              actions: [
                IconButton(
                  tooltip: 'Typography settings',
                  icon: const Icon(Icons.text_fields_rounded),
                  onPressed: _showTypographySheet,
                ),
                IconButton(
                  tooltip: 'Distraction-free mode',
                  icon: const Icon(Icons.fullscreen_rounded),
                  onPressed: () => setState(() => _distractionFree = true),
                ),
              ],
            ),
      body: GestureDetector(
        onTap: _distractionFree
            ? () => setState(() => _distractionFree = false)
            : null,
        child: ListView(
          padding: EdgeInsets.fromLTRB(24, _distractionFree ? 56 : 16, 24, 40),
          children: [
            Text(
              '${item.category.toUpperCase()} · ${item.mood.toUpperCase()}',
              style: FlirtlyTypography.overline(color: cs.primary),
            ),
            const SizedBox(height: 14),
            if (item.title != null && item.title!.isNotEmpty) ...[
              Text(
                item.title!,
                style: FlirtlyTypography.display(color: cs.onSurface, size: 28),
              ),
              const SizedBox(height: 8),
            ],
            if (item.authorName != null && item.authorName!.isNotEmpty) ...[
              Text(
                item.authorName!,
                style: FlirtlyTypography.literary(
                  color: cs.onSurfaceVariant,
                  size: 16,
                  style: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 22),
            ],
            Divider(color: cs.outline),
            const SizedBox(height: 24),
            SelectableText(
              item.body,
              style: TextStyle(
                fontFamily: reader.useSerif
                    ? FlirtlyTypography.serifFamily
                    : FlirtlyTypography.sansFamily,
                fontSize: item.type == ContentType.quote
                    ? reader.fontSize + 3
                    : reader.fontSize,
                height: reader.lineHeight,
                color: cs.onSurface,
              ),
            ),
            const SizedBox(height: 36),
            if (!_distractionFree) ...[
              // Action Row
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    onPressed: () async {
                      final next = await db.toggleFavorite(item.id);
                      setState(() => _isFav = next);
                      ref.read(dataRefreshProvider.notifier).bump();
                    },
                    icon: Icon(
                      _isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 18,
                    ),
                    label: Text(_isFav ? 'Favorited' : 'Favorite'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final next = await db.toggleBookmark(item.id);
                      setState(() => _isBookmarked = next);
                      ref.read(dataRefreshProvider.notifier).bump();
                    },
                    icon: Icon(
                      _isBookmarked
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 18,
                    ),
                    label: Text(_isBookmarked ? 'Saved' : 'Bookmark'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _addToCollection,
                    icon: const Icon(Icons.playlist_add_rounded, size: 18),
                    label: const Text('Collect'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      final credit = item.authorName != null
                          ? '\n— ${item.authorName}'
                          : '';
                      Clipboard.setData(
                        ClipboardData(text: '${item.body}$credit'),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    label: const Text('Copy'),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      final credit = item.authorName != null
                          ? '\n— ${item.authorName}'
                          : '';
                      SharePlus.instance.share(
                        ShareParams(text: '${item.body}$credit\n\nvia Flirtly'),
                      );
                    },
                    icon: const Icon(Icons.share_outlined, size: 18),
                    label: const Text('Share'),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              // Attribution & Rights provenance block
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cs.outline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SOURCE & RIGHTS PROVENANCE',
                      style: FlirtlyTypography.overline(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Source: ${item.sourceName}',
                      style: FlirtlyTypography.body(
                        size: 13,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      'License: ${item.license}',
                      style: FlirtlyTypography.body(
                        size: 12.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Status: ${item.rightsStatus} · Verified ${item.verifiedAt}',
                      style: FlirtlyTypography.body(
                        size: 12,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Center(
                child: Text(
                  'Tap anywhere to exit distraction-free reading',
                  style: FlirtlyTypography.label(
                    color: cs.onSurfaceVariant,
                    size: 11.5,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _distractionFree
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _readingCompletedToday ? null : _completeReading,
                    icon: Icon(
                      _readingCompletedToday
                          ? Icons.check_circle_outline_rounded
                          : Icons.menu_book_rounded,
                    ),
                    label: Text(
                      _readingCompletedToday
                          ? 'Reading completed today'
                          : 'I finished reading',
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}

class AuthorDirectoryScreen extends ConsumerWidget {
  const AuthorDirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Authors & Poets')),
      body: FutureBuilder<List<Author>>(
        future: db.getAuthors(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final authors = snap.data ?? const [];
          if (authors.isEmpty) {
            return const EmptyEditorialState(
              icon: Icons.person_outline,
              title: 'No authors loaded',
              message: 'Authors will appear once the literary catalog is initialized.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: authors.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final a = authors[i];
              return ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(color: cs.outline),
                ),
                tileColor: cs.surfaceContainerLowest,
                leading: CircleAvatar(
                  backgroundColor: cs.primary,
                  child: Text(
                    a.name.substring(0, 1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'serif',
                    ),
                  ),
                ),
                title: Text(
                  a.name,
                  style: FlirtlyTypography.section(
                    color: cs.onSurface,
                    size: 16.5,
                  ),
                ),
                subtitle: Text(
                  '${a.nationality} · ${a.lifespan} · ${a.poemCount} poems',
                  style: FlirtlyTypography.body(
                    color: cs.onSurfaceVariant,
                    size: 12.5,
                  ),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => AuthorProfileScreen(author: a),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AuthorProfileScreen extends ConsumerWidget {
  final Author author;
  const AuthorProfileScreen({super.key, required this.author});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(author.name)),
      body: FutureBuilder(
        future: Future.wait([
          db.getItems(
            type: ContentType.poem,
            authorName: author.name,
            limit: 100,
          ),
          db.getItems(
            type: ContentType.quote,
            authorName: author.name,
            limit: 50,
          ),
        ]),
        builder: (context, snap) {
          final poems = snap.hasData ? snap.data![0] : <ContentItem>[];
          final quotes = snap.hasData ? snap.data![1] : <ContentItem>[];
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: cs.primary,
                  child: Text(
                    author.name.substring(0, 1),
                    style: FlirtlyTypography.display(
                      color: Colors.white,
                      size: 34,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                author.name,
                textAlign: TextAlign.center,
                style: FlirtlyTypography.title(color: cs.onSurface, size: 24),
              ),
              const SizedBox(height: 4),
              Text(
                '${author.nationality} · ${author.lifespan}',
                textAlign: TextAlign.center,
                style: FlirtlyTypography.label(color: cs.primary),
              ),
              const SizedBox(height: 16),
              Text(
                author.biography,
                style: FlirtlyTypography.body(color: cs.onSurface, size: 15),
              ),
              const SizedBox(height: 8),
              Text(
                author.literaryBackground,
                style: FlirtlyTypography.body(
                  color: cs.onSurfaceVariant,
                  size: 13,
                ),
              ),
              if (quotes.isNotEmpty) ...[
                const SizedBox(height: 24),
                const EditorialSectionHeader(title: 'Notable Quotes'),
                const SizedBox(height: 10),
                ...quotes.map(
                  (q) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ContentItemTile(
                      item: q,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ContentDetailScreen(item: q),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
              if (poems.isNotEmpty) ...[
                const SizedBox(height: 24),
                EditorialSectionHeader(title: 'Poems (${poems.length})'),
                const SizedBox(height: 10),
                ...poems.map(
                  (p) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ContentItemTile(
                      item: p,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ContentDetailScreen(item: p),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
