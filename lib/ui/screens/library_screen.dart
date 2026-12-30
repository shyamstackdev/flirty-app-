import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models/content_models.dart';
import '../widgets/editorial_widgets.dart';
import 'detail_screens.dart';
import 'extra_screens.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dataRefreshProvider);
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Library'),
          actions: [
            IconButton(
              tooltip: 'New Collection',
              icon: const Icon(Icons.create_new_folder_outlined),
              onPressed: () => _createCollectionDialog(context, ref),
            ),
            IconButton(
              tooltip: 'Settings & Privacy',
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            labelColor: cs.primary,
            unselectedLabelColor: cs.onSurfaceVariant,
            indicatorColor: cs.primary,
            tabs: const [
              Tab(text: 'Favorites'),
              Tab(text: 'Bookmarks'),
              Tab(text: 'Collections'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Favorites
            FutureBuilder<List<ContentItem>>(
              future: db.getFavorites(),
              builder: (context, snap) {
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return const EmptyEditorialState(
                    icon: Icons.favorite_border_rounded,
                    title: 'No favorites yet',
                    message: 'Tap the heart on any quote, poem, flirty line, or message to keep it here.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => ContentItemTile(
                    item: items[i],
                    showTypeBadge: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ContentDetailScreen(item: items[i])),
                    ),
                  ),
                );
              },
            ),
            // Bookmarks
            FutureBuilder<List<ContentItem>>(
              future: db.getBookmarks(),
              builder: (context, snap) {
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return const EmptyEditorialState(
                    icon: Icons.bookmark_border_rounded,
                    title: 'No bookmarks yet',
                    message: 'Bookmark longer poems and reflections to finish reading them offline.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => ContentItemTile(
                    item: items[i],
                    showTypeBadge: true,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ContentDetailScreen(item: items[i])),
                    ),
                  ),
                );
              },
            ),
            // Collections
            FutureBuilder<List<UserCollection>>(
              future: db.getCollections(),
              builder: (context, snap) {
                final cols = snap.data ?? const [];
                if (cols.isEmpty) {
                  return EmptyEditorialState(
                    icon: Icons.collections_bookmark_outlined,
                    title: 'Personal Collections',
                    message: 'Curate your own anthologies of favorite quotes and poems.',
                    actionLabel: 'Create Collection',
                    onAction: () => _createCollectionDialog(context, ref),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cols.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final col = cols[i];
                    return ListTile(
                      tileColor: cs.surfaceContainerLowest,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: cs.outline),
                      ),
                      leading: Icon(Icons.folder_outlined, color: cs.primary),
                      title: Text(col.name, style: FlirtlyTypography.section(color: cs.onSurface, size: 16.5)),
                      subtitle: Text('${col.itemCount} saved items'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded, size: 20),
                        onPressed: () async {
                          await db.deleteCollection(col.id);
                          ref.read(dataRefreshProvider.notifier).bump();
                        },
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => _CollectionDetailScreen(collection: col)),
                      ),
                    );
                  },
                );
              },
            ),
            // History
            FutureBuilder<List<ContentItem>>(
              future: db.getRecentlyViewed(limit: 50),
              builder: (context, snap) {
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return const EmptyEditorialState(
                    icon: Icons.history_rounded,
                    title: 'No reading history yet',
                    message: 'Poems and quotes you open will appear here for easy return.',
                  );
                }
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          await db.clearRecentlyViewed();
                          ref.read(dataRefreshProvider.notifier).bump();
                        },
                        child: const Text('Clear History'),
                      ),
                    ),
                    ...items.map((item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ContentItemTile(
                            item: item,
                            showTypeBadge: true,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => ContentDetailScreen(item: item)),
                            ),
                          ),
                        )),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _createCollectionDialog(BuildContext context, WidgetRef ref) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Collection'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Collection Name')),
            const SizedBox(height: 10),
            TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description (optional)')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.trim().isNotEmpty) {
                await ref.read(dbProvider).createCollection(nameCtrl.text, description: descCtrl.text);
                ref.read(dataRefreshProvider.notifier).bump();
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}

class _CollectionDetailScreen extends ConsumerWidget {
  final UserCollection collection;
  const _CollectionDetailScreen({required this.collection});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(dataRefreshProvider);
    final db = ref.read(dbProvider);
    return Scaffold(
      appBar: AppBar(title: Text(collection.name)),
      body: FutureBuilder<List<ContentItem>>(
        future: db.getCollectionItems(collection.id),
        builder: (context, snap) {
          final items = snap.data ?? const [];
          if (items.isEmpty) {
            return const EmptyEditorialState(
              icon: Icons.collections_outlined,
              title: 'Collection is empty',
              message: 'Open any quote or poem and tap Collect to add it here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) => ContentItemTile(
              item: items[i],
              showTypeBadge: true,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ContentDetailScreen(item: items[i])),
              ),
            ),
          );
        },
      ),
    );
  }
}
