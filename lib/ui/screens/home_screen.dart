import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models/content_models.dart';
import '../../services/daily_streak_service.dart';
import '../widgets/editorial_widgets.dart';
import '../screens/detail_screens.dart';
import '../screens/extra_screens.dart';

class HomeScreen extends ConsumerWidget {
  final void Function(int tabIndex) onNavigateTab;
  final void Function(ContentType type, {String? category}) onOpenDiscover;

  const HomeScreen({
    super.key,
    required this.onNavigateTab,
    required this.onOpenDiscover,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refreshToken = ref.watch(dataRefreshProvider);
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;
    final todayStr = DateFormat('EEEE, MMMM d').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FLIRTLY',
              style: FlirtlyTypography.title(color: cs.primary, size: 22).copyWith(letterSpacing: 2.2),
            ),
            Text(
              'WORDS. FEELINGS. STORIES.',
              style: FlirtlyTypography.overline(color: cs.onSurfaceVariant).copyWith(fontSize: 9.2),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Quote Calendar',
            icon: const Icon(Icons.calendar_today_outlined, size: 20),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const QuoteCalendarScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings & Privacy',
            icon: const Icon(Icons.tune_rounded, size: 22),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: FutureBuilder(
        future: Future.wait([
          db.getDailyItem(ContentType.quote),
          db.getDailyItem(ContentType.poem),
          db.getDailyItem(ContentType.affirmation),
          db.getDailyItem(ContentType.prompt),
          db.getItems(type: ContentType.flirtLine, limit: 3),
          db.getItems(type: ContentType.romanticMessage, limit: 2),
          db.getRecentlyViewed(limit: 3),
          db.getAuthors(),
          db.getCatalogCounts(),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return EmptyEditorialState(
              icon: Icons.error_outline,
              title: 'Could not load library',
              message: 'Please reopen the app to restore your local catalog.',
            );
          }

          final results = snapshot.data!;
          final dailyQuote = results[0] as ContentItem?;
          final featuredPoem = results[1] as ContentItem?;
          final affirmation = results[2] as ContentItem?;
          final prompt = results[3] as ContentItem?;
          final flirty = results[4] as List<ContentItem>;
          final messages = results[5] as List<ContentItem>;
          final recent = results[6] as List<ContentItem>;
          final authors = results[7] as List<Author>;
          final counts = results[8] as Map<String, int>;
          final totalRecords = counts.values.fold<int>(0, (a, b) => a + b);

          return RefreshIndicator(
            onRefresh: () async => ref.read(dataRefreshProvider.notifier).bump(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 32),
              children: [
                // Greeting & Date
                Text(todayStr.toUpperCase(), style: FlirtlyTypography.overline(color: cs.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(
                  _greeting(),
                  style: FlirtlyTypography.display(color: cs.onSurface, size: 30),
                ),
                const SizedBox(height: 14),
                _DailyStreakCard(
                  key: ValueKey(refreshToken),
                  onRead: () => onOpenDiscover(ContentType.poem),
                  onWrite: () => onNavigateTab(2),
                ),
                const SizedBox(height: 18),

                // Quote of the Day (Hero editorial panel)
                if (dailyQuote != null) _DailyQuoteCard(item: dailyQuote, onOpenStudio: () {
                  ref.read(studioPrefillProvider.notifier).setContent(
                        dailyQuote.body,
                        dailyQuote.authorName ?? '',
                      );
                  onNavigateTab(3);
                }),
                const SizedBox(height: 24),

                // Browse Categories (compact horizontal row)
                const EditorialSectionHeader(title: 'Browse Categories'),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _CategoryChip('Love', Icons.favorite_outline, () => onOpenDiscover(ContentType.quote, category: 'Love')),
                      _CategoryChip('Poetry', Icons.menu_book_outlined, () => onOpenDiscover(ContentType.poem)),
                      _CategoryChip('Flirty Lines', Icons.auto_awesome_outlined, () => onOpenDiscover(ContentType.flirtLine)),
                      _CategoryChip('Messages', Icons.mail_outline_rounded, () => onOpenDiscover(ContentType.romanticMessage)),
                      _CategoryChip('Wisdom', Icons.lightbulb_outline_rounded, () => onOpenDiscover(ContentType.quote, category: 'Wisdom')),
                      _CategoryChip('Moods', Icons.mood_outlined, () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const MoodDiscoveryScreen()),
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 26),

                // Quick actions: Surprise Me & Reading Journey
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.shuffle_rounded,
                        title: 'Surprise Me',
                        subtitle: 'A random gem',
                        onTap: () async {
                          final r = await db.getRandomItem();
                          if (r != null && context.mounted) {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ContentDetailScreen(item: r)),
                            );
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionTile(
                        icon: Icons.auto_stories_outlined,
                        title: 'Library Stats',
                        subtitle: '$totalRecords works offline',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const ReadingJourneyScreen()),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),

                // Featured Poetry
                if (featuredPoem != null) ...[
                  EditorialSectionHeader(
                    title: 'Featured Poetry',
                    actionLabel: 'Read All',
                    onAction: () => onOpenDiscover(ContentType.poem),
                  ),
                  const SizedBox(height: 10),
                  ContentItemTile(
                    item: featuredPoem,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ContentDetailScreen(item: featuredPoem)),
                    ),
                    onOpenStudio: () {
                      ref.read(studioPrefillProvider.notifier).setContent(
                            featuredPoem.body.split('\n').take(4).join('\n'),
                            featuredPoem.authorName ?? '',
                          );
                      onNavigateTab(3);
                    },
                  ),
                  const SizedBox(height: 26),
                ],

                // Daily Affirmation
                if (affirmation != null) ...[
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cs.primaryContainer.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: cs.outline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DAILY AFFIRMATION', style: FlirtlyTypography.overline(color: cs.primary)),
                        const SizedBox(height: 8),
                        Text(
                          affirmation.body,
                          style: FlirtlyTypography.literary(color: cs.onSurface, size: 17.5, style: FontStyle.italic),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                ],

                // Flirty Lines preview
                if (flirty.isNotEmpty) ...[
                  EditorialSectionHeader(
                    title: 'Flirty Lines',
                    actionLabel: 'Explore',
                    onAction: () => onOpenDiscover(ContentType.flirtLine),
                  ),
                  const SizedBox(height: 10),
                  ...flirty.map((line) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ContentItemTile(
                          item: line,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ContentDetailScreen(item: line)),
                          ),
                          onOpenStudio: () {
                            ref.read(studioPrefillProvider.notifier).setContent(line.body, 'Flirtly');
                            onNavigateTab(3);
                          },
                        ),
                      )),
                  const SizedBox(height: 18),
                ],

                // Daily Writing Prompt
                if (prompt != null) ...[
                  EditorialSectionHeader(
                    title: 'Daily Writing Prompt',
                    actionLabel: 'Write Now',
                    onAction: () => onNavigateTab(2),
                  ),
                  const SizedBox(height: 10),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => onNavigateTab(2),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: cs.outline),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.edit_note_rounded, color: cs.primary, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              prompt.body,
                              style: FlirtlyTypography.literary(color: cs.onSurface, size: 16, height: 1.5),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                ],

                // Romantic Messages preview
                if (messages.isNotEmpty) ...[
                  EditorialSectionHeader(
                    title: 'Romantic Messages',
                    actionLabel: 'See All',
                    onAction: () => onOpenDiscover(ContentType.romanticMessage),
                  ),
                  const SizedBox(height: 10),
                  ...messages.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ContentItemTile(
                          item: m,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ContentDetailScreen(item: m)),
                          ),
                        ),
                      )),
                  const SizedBox(height: 18),
                ],

                // Author Spotlight
                if (authors.isNotEmpty) ...[
                  EditorialSectionHeader(
                    title: 'Author Spotlight',
                    actionLabel: 'Directory',
                    onAction: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AuthorDirectoryScreen()),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Builder(builder: (context) {
                    final spotlight = authors.first;
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => AuthorProfileScreen(author: spotlight)),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: cs.outline),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 26,
                              backgroundColor: cs.primary,
                              child: Text(
                                spotlight.name.substring(0, 1),
                                style: FlirtlyTypography.title(color: Colors.white, size: 22),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    spotlight.name,
                                    style: FlirtlyTypography.section(color: cs.onSurface, size: 17),
                                  ),
                                  Text(
                                    '${spotlight.nationality} · ${spotlight.lifespan}',
                                    style: FlirtlyTypography.label(color: cs.primary, size: 11.5),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    spotlight.biography,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 13),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 26),
                ],

                // Continue Reading
                if (recent.isNotEmpty) ...[
                  EditorialSectionHeader(
                    title: 'Continue Reading',
                    actionLabel: 'History',
                    onAction: () => onNavigateTab(4),
                  ),
                  const SizedBox(height: 10),
                  ...recent.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ContentItemTile(
                          item: r,
                          showTypeBadge: true,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => ContentDetailScreen(item: r)),
                          ),
                        ),
                      )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DailyQuoteCard extends ConsumerWidget {
  final ContentItem item;
  final VoidCallback onOpenStudio;

  const _DailyQuoteCard({required this.item, required this.onOpenStudio});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: FlirtlyColors.deepBurgundy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'QUOTE OF THE DAY',
                style: FlirtlyTypography.overline(color: FlirtlyColors.softRose),
              ),
              const Spacer(),
              IconButton(
                onPressed: () async {
                  await db.toggleFavorite(item.id);
                  ref.read(dataRefreshProvider.notifier).bump();
                },
                icon: Icon(
                  item.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: FlirtlyColors.softRose,
                  size: 20,
                ),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '“${item.body}”',
            style: FlirtlyTypography.literary(
              color: FlirtlyColors.warmCream,
              size: 21,
              height: 1.5,
              style: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '— ${item.authorName ?? "Unknown"}',
            style: FlirtlyTypography.label(color: FlirtlyColors.softRose, size: 12.5),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: onOpenStudio,
                icon: const Icon(Icons.palette_outlined, size: 16),
                label: const Text('Create Image'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: FlirtlyColors.warmCream,
                  side: const BorderSide(color: FlirtlyColors.softRose, width: 1),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                tooltip: 'Share Quote',
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: '“${item.body}”\n— ${item.authorName ?? ""}\n\nvia Flirtly'),
                ),
                icon: const Icon(Icons.share_outlined, color: FlirtlyColors.softRose, size: 20),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _CategoryChip(this.label, this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: Icon(icon, size: 16, color: cs.primary),
        label: Text(label),
        onPressed: onTap,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
    );
  }
}

class _DailyStreakCard extends StatelessWidget {
  final VoidCallback onRead;
  final VoidCallback onWrite;

  const _DailyStreakCard({
    super.key,
    required this.onRead,
    required this.onWrite,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return FutureBuilder<List<Object>>(
      future: Future.wait<Object>([
        DailyStreakService.currentStreak(),
        DailyStreakService.completedReadingToday(),
        DailyStreakService.completedWritingToday(),
      ]),
      builder: (context, snapshot) {
        final values = snapshot.data;
        final streak = values == null ? 0 : values[0] as int;
        final readToday = values != null && values[1] as bool;
        final wroteToday = values != null && values[2] as bool;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cs.primaryContainer,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: cs.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '$streak',
                    style: FlirtlyTypography.display(color: cs.primary, size: 32),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'day streak',
                          style: FlirtlyTypography.section(color: cs.onSurface, size: 17),
                        ),
                        Text(
                          'Complete BOTH activities to count today.',
                          style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 12.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 16,
                runSpacing: 6,
                children: [
                  _StreakActivityLabel(
                    label: 'Reading',
                    complete: readToday,
                    color: cs.primary,
                    textColor: cs.onSurface,
                  ),
                  _StreakActivityLabel(
                    label: 'Writing',
                    complete: wroteToday,
                    color: cs.primary,
                    textColor: cs.onSurface,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                readToday && wroteToday
                    ? 'Great work! Today’s streak is complete.'
                    : readToday || wroteToday
                        ? 'One done. Complete the other activity to count today.'
                        : 'Read something, then save some writing.',
                style: FlirtlyTypography.body(
                  color: cs.onSurface,
                  size: 13,
                  weight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: readToday ? null : onRead,
                      child: Text(readToday ? 'Reading done' : 'Read something'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: wroteToday ? null : onWrite,
                      child: Text(wroteToday ? 'Writing done' : 'Write something'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StreakActivityLabel extends StatelessWidget {
  final String label;
  final bool complete;
  final Color color;
  final Color textColor;

  const _StreakActivityLabel({
    required this.label,
    required this.complete,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '${complete ? 'Done' : 'To do'}: $label',
      style: FlirtlyTypography.label(
        color: complete ? color : textColor,
        size: 12,
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outline),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.primaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: cs.primary, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: FlirtlyTypography.label(color: cs.onSurface, size: 13)),
                  Text(
                    subtitle,
                    style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 11.5),
                    overflow: TextOverflow.ellipsis,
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
