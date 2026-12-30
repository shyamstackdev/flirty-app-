import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models/content_models.dart';
import '../widgets/editorial_widgets.dart';
import 'detail_screens.dart';

class ReadScreen extends ConsumerStatefulWidget {
  final VoidCallback onGoToStudio;
  const ReadScreen({super.key, required this.onGoToStudio});

  @override
  ConsumerState<ReadScreen> createState() => _ReadScreenState();
}

class _ReadScreenState extends ConsumerState<ReadScreen> {
  String _selectedCategory = 'All';
  String _search = '';

  @override
  Widget build(BuildContext context) {
    ref.watch(dataRefreshProvider);
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Read Poetry'),
        actions: [
          IconButton(
            tooltip: 'Poets & Authors',
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AuthorDirectoryScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search poems or poets...',
                prefixIcon: Icon(Icons.search_rounded, size: 20),
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          FutureBuilder<List<String>>(
            future: db.getCategoriesForType(ContentType.poem),
            builder: (context, snap) {
              final cats = ['All', ...(snap.data ?? const [])];
              return SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: cats.length,
                  itemBuilder: (context, i) {
                    final cat = cats[i];
                    final selected = _selectedCategory == cat;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(cat),
                        selected: selected,
                        onSelected: (_) => setState(() => _selectedCategory = cat),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Expanded(
            child: FutureBuilder<List<ContentItem>>(
              future: db.getItems(
                type: ContentType.poem,
                category: _selectedCategory,
                search: _search,
                limit: 300,
              ),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final poems = snap.data ?? const [];
                if (poems.isEmpty) {
                  return const EmptyEditorialState(
                    icon: Icons.auto_stories_outlined,
                    title: 'No poems found',
                    message: 'Try another category or clear your search.',
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  itemCount: poems.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final poem = poems[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ContentDetailScreen(item: poem)),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: cs.outline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    poem.title ?? 'Untitled Poem',
                                    style: FlirtlyTypography.section(color: cs.onSurface, size: 17.5),
                                  ),
                                ),
                                Icon(
                                  poem.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                  size: 18,
                                  color: poem.isFavorite ? cs.primary : cs.onSurfaceVariant,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${poem.authorName ?? "Unknown"} · ${poem.lineCount} lines · ${poem.category}',
                              style: FlirtlyTypography.label(color: cs.primary, size: 11.5),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              poem.body.split('\n').take(3).join('\n'),
                              style: FlirtlyTypography.literary(
                                color: cs.onSurfaceVariant,
                                size: 14.5,
                                height: 1.55,
                                style: FontStyle.italic,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
