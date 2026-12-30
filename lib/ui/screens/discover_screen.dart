import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/providers.dart';
import '../../domain/models/content_models.dart';
import '../widgets/editorial_widgets.dart';
import 'detail_screens.dart';

class DiscoverScreen extends ConsumerStatefulWidget {
  final ContentType initialType;
  final String? initialCategory;
  final VoidCallback onGoToStudio;

  const DiscoverScreen({
    super.key,
    this.initialType = ContentType.quote,
    this.initialCategory,
    required this.onGoToStudio,
  });

  @override
  ConsumerState<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends ConsumerState<DiscoverScreen> {
  final _searchController = TextEditingController();
  late ContentType _selectedType;
  String _selectedCategory = 'All';
  String _query = '';
  bool _isGlobalSearch = false;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
    _selectedCategory = widget.initialCategory ?? 'All';
  }

  @override
  void didUpdateWidget(covariant DiscoverScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialType != widget.initialType ||
        oldWidget.initialCategory != widget.initialCategory) {
      setState(() {
        _selectedType = widget.initialType;
        _selectedCategory = widget.initialCategory ?? 'All';
        _isGlobalSearch = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(dataRefreshProvider);
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover'),
        actions: [
          IconButton(
            tooltip: 'Author Directory',
            icon: const Icon(Icons.people_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AuthorDirectoryScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Random Item',
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: () async {
              final r = await db.getRandomItem(type: _isGlobalSearch ? null : _selectedType);
              if (r != null && context.mounted) {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ContentDetailScreen(item: r)),
                );
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search quotes, poems, authors, lines...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _isGlobalSearch = false;
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                setState(() {
                  _query = v;
                  _isGlobalSearch = v.trim().isNotEmpty;
                });
              },
              onSubmitted: (v) => db.saveSearchQuery(v),
            ),
          ),

          // Content Type Tabs
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final t in [
                  ContentType.quote,
                  ContentType.flirtLine,
                  ContentType.romanticMessage,
                  ContentType.poem,
                  ContentType.prompt,
                  ContentType.affirmation,
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(t.label),
                      selected: !_isGlobalSearch && _selectedType == t,
                      onSelected: (_) {
                        setState(() {
                          _isGlobalSearch = false;
                          _selectedType = t;
                          _selectedCategory = 'All';
                        });
                      },
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Category Filter Chips
          if (!_isGlobalSearch)
            FutureBuilder<List<String>>(
              future: db.getCategoriesForType(_selectedType),
              builder: (context, snap) {
                final cats = ['All', ...(snap.data ?? const [])];
                if (cats.length <= 1) return const SizedBox.shrink();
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
                        padding: const EdgeInsets.only(right: 6),
                        child: FilterChip(
                          label: Text(cat, style: TextStyle(fontSize: 11.5, color: selected ? Colors.white : cs.onSurface)),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor: cs.primary,
                          onSelected: (_) => setState(() => _selectedCategory = cat),
                          visualDensity: VisualDensity.compact,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          const SizedBox(height: 8),

          // Results
          Expanded(
            child: FutureBuilder<List<ContentItem>>(
              future: db.getItems(
                type: _isGlobalSearch ? null : _selectedType,
                category: _isGlobalSearch ? null : _selectedCategory,
                search: _query,
                limit: 150,
              ),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return EmptyEditorialState(
                    icon: Icons.search_off_rounded,
                    title: 'No matching words found',
                    message: 'Try a different keyword or clear your filters to explore more.',
                    actionLabel: 'Clear Filters',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedCategory = 'All';
                        _isGlobalSearch = false;
                      });
                    },
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final item = items[i];
                    return ContentItemTile(
                      item: item,
                      showTypeBadge: _isGlobalSearch,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ContentDetailScreen(item: item)),
                      ),
                      onOpenStudio: () {
                        ref.read(studioPrefillProvider.notifier).setContent(
                              item.type == ContentType.poem
                                  ? item.body.split('\n').take(4).join('\n')
                                  : item.body,
                              item.authorName ?? '',
                            );
                        widget.onGoToStudio();
                      },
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
