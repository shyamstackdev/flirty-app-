import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../../domain/models/content_models.dart';
import '../seed/original_content.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const _dbName = 'flirtly_v1.db';
  static const _dbVersion = 1;
  final _uuid = const Uuid();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // --- PUBLIC LITERARY CATALOG ---
    await db.execute('''
      CREATE TABLE content_sources (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        url TEXT NOT NULL,
        terms_status TEXT NOT NULL,
        license TEXT NOT NULL,
        notes TEXT NOT NULL,
        verified_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE authors (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        nationality TEXT,
        lifespan TEXT,
        biography TEXT,
        literary_background TEXT,
        source_url TEXT,
        poem_count INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE content_items (
        id TEXT PRIMARY KEY,
        type TEXT NOT NULL,
        title TEXT,
        body TEXT NOT NULL,
        author_name TEXT,
        author_id TEXT,
        category TEXT NOT NULL,
        mood TEXT,
        tags_json TEXT,
        source_name TEXT NOT NULL,
        source_url TEXT,
        rights_status TEXT NOT NULL,
        license TEXT NOT NULL,
        attribution TEXT NOT NULL,
        verified_at TEXT NOT NULL,
        line_count INTEGER DEFAULT 1,
        pack_version TEXT DEFAULT '1.0.0',
        language TEXT DEFAULT 'en'
      )
    ''');

    await db.execute('CREATE INDEX idx_content_type ON content_items(type)');
    await db.execute('CREATE INDEX idx_content_category ON content_items(category)');
    await db.execute('CREATE INDEX idx_content_author ON content_items(author_name)');

    // --- PRIVATE USER DATA (STRICTLY SEPARATED, NEVER PUBLISHED) ---
    await db.execute('''
      CREATE TABLE favorites (
        content_id TEXT PRIMARY KEY,
        saved_at INTEGER NOT NULL,
        FOREIGN KEY (content_id) REFERENCES content_items(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE bookmarks (
        content_id TEXT PRIMARY KEY,
        saved_at INTEGER NOT NULL,
        FOREIGN KEY (content_id) REFERENCES content_items(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE recently_viewed (
        content_id TEXT PRIMARY KEY,
        viewed_at INTEGER NOT NULL,
        FOREIGN KEY (content_id) REFERENCES content_items(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE search_history (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        query TEXT NOT NULL UNIQUE,
        searched_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE collections (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT DEFAULT '',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE collection_items (
        collection_id TEXT NOT NULL,
        content_id TEXT NOT NULL,
        added_at INTEGER NOT NULL,
        PRIMARY KEY (collection_id, content_id),
        FOREIGN KEY (collection_id) REFERENCES collections(id) ON DELETE CASCADE,
        FOREIGN KEY (content_id) REFERENCES content_items(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE writing_docs (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        doc_type TEXT NOT NULL,
        folder TEXT DEFAULT 'General',
        is_bold INTEGER DEFAULT 0,
        is_italic INTEGER DEFAULT 0,
        text_align TEXT DEFAULT 'left',
        font_size REAL DEFAULT 17,
        line_spacing REAL DEFAULT 1.6,
        font_family TEXT DEFAULT 'serif',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE journal_entries (
        id TEXT PRIMARY KEY,
        entry_date TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        mood TEXT DEFAULT 'Calm',
        gratitude TEXT DEFAULT '',
        entry_period TEXT DEFAULT 'daily',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_journal_date ON journal_entries(entry_date DESC)');

    await db.execute('''
      CREATE TABLE letters (
        id TEXT PRIMARY KEY,
        letter_type TEXT NOT NULL,
        recipient TEXT DEFAULT '',
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        signature TEXT DEFAULT '',
        paper_style TEXT DEFAULT 'cream',
        font_style TEXT DEFAULT 'serif',
        is_time_capsule INTEGER DEFAULT 0,
        open_date TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE studio_projects (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        source_content_id TEXT,
        design_json TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE prompt_progress (
        prompt_id TEXT PRIMARY KEY,
        completed_at INTEGER NOT NULL
      )
    ''');

    await _seedCatalog(db);
  }

  Future<void> _seedCatalog(Database db) async {
    final batch = db.batch();

    // 1. Source & licensing register
    for (final src in kVerifiedSources) {
      batch.insert('content_sources', src, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    // 2. Authors from verified PoetryDB JSON asset
    try {
      final authorsJson = await rootBundle.loadString('assets/content/authors_pd.json');
      final authorsList = jsonDecode(authorsJson) as List<dynamic>;
      for (final a in authorsList) {
        final m = a as Map<String, dynamic>;
        batch.insert(
          'authors',
          {
            'id': m['id'] as String,
            'name': m['name'] as String,
            'nationality': m['nationality'] as String? ?? 'Unknown',
            'lifespan': m['lifespan'] as String? ?? '',
            'biography': m['biography'] as String? ?? '',
            'literary_background': m['literary_background'] as String? ?? '',
            'source_url': m['source_url'] as String?,
            'poem_count': m['poem_count'] as int? ?? 0,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    } catch (_) {}

    // 3. Verified public-domain poems from PoetryDB JSON asset
    try {
      final poemsJson = await rootBundle.loadString('assets/content/poetry_pd.json');
      final poemsList = jsonDecode(poemsJson) as List<dynamic>;
      for (final item in poemsList) {
        final m = item as Map<String, dynamic>;
        batch.insert(
          'content_items',
          {
            'id': m['id'] as String,
            'type': ContentType.poem.dbValue,
            'title': m['title'] as String?,
            'body': m['body'] as String,
            'author_name': m['author'] as String?,
            'author_id': m['author_id'] as String?,
            'category': m['category'] as String? ?? 'Classical Poetry',
            'mood': _moodForCategory(m['category'] as String? ?? ''),
            'tags_json': jsonEncode(m['tags'] ?? []),
            'source_name': m['source_name'] as String? ?? 'PoetryDB',
            'source_url': m['source_url'] as String?,
            'rights_status': m['rights_status'] as String? ?? 'public_domain_verified',
            'license': m['license'] as String? ?? 'CC BY 4.0 (data) / Public Domain (text)',
            'attribution': m['attribution'] as String? ?? '',
            'verified_at': m['verified_at'] as String? ?? '2026-12-30',
            'line_count': m['line_count'] as int? ?? 1,
            'pack_version': '1.0.0',
            'language': 'en',
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
    } catch (_) {}

    // 4. Verified classic quotes & original Flirtly libraries
    for (final q in buildSeedQuotes()) {
      batch.insert('content_items', q.toDbMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    for (final fl in buildSeedFlirtyLines()) {
      batch.insert('content_items', fl.toDbMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    for (final msg in buildSeedMessages()) {
      batch.insert('content_items', msg.toDbMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    for (final prm in buildSeedPrompts()) {
      batch.insert('content_items', prm.toDbMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
    }
    for (final aff in buildSeedAffirmations()) {
      batch.insert('content_items', aff.toDbMap(), conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    // 5. Default starter collection
    final now = DateTime.now().millisecondsSinceEpoch;
    batch.insert(
      'collections',
      {
        'id': 'col-favorites-anthology',
        'name': 'My Evening Readings',
        'description': 'A private anthology of lines and poems worth returning to.',
        'created_at': now,
        'updated_at': now,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    await batch.commit(noResult: true);
  }

  String _moodForCategory(String cat) {
    final c = cat.toLowerCase();
    if (c.contains('sad') || c.contains('heartbreak')) return 'Melancholic';
    if (c.contains('love') || c.contains('romantic')) return 'Romantic';
    if (c.contains('nature')) return 'Peaceful';
    if (c.contains('philosoph')) return 'Reflective';
    if (c.contains('inspir')) return 'Uplifting';
    return 'Thoughtful';
  }

  // --- QUERY HELPERS ---

  Future<Set<String>> _getIdSet(Database db, String table) async {
    final rows = await db.query(table, columns: ['content_id']);
    return rows.map((r) => r['content_id'] as String).toSet();
  }

  Future<List<ContentItem>> getItems({
    ContentType? type,
    String? category,
    String? mood,
    String? authorName,
    String? search,
    int limit = 100,
    int offset = 0,
  }) async {
    final db = await database;
    final whereParts = <String>[];
    final args = <Object?>[];

    if (type != null) {
      whereParts.add('type = ?');
      args.add(type.dbValue);
    }
    if (category != null && category != 'All') {
      whereParts.add('category = ?');
      args.add(category);
    }
    if (mood != null && mood != 'All') {
      whereParts.add('mood = ?');
      args.add(mood);
    }
    if (authorName != null && authorName.isNotEmpty) {
      whereParts.add('author_name = ?');
      args.add(authorName);
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = '%${search.trim().toLowerCase()}%';
      whereParts.add('(LOWER(body) LIKE ? OR LOWER(COALESCE(title, "")) LIKE ? OR LOWER(COALESCE(author_name, "")) LIKE ? OR LOWER(category) LIKE ?)');
      args.addAll([q, q, q, q]);
    }

    final rows = await db.query(
      'content_items',
      where: whereParts.isEmpty ? null : whereParts.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id ASC',
      limit: limit,
      offset: offset,
    );

    final favs = await _getIdSet(db, 'favorites');
    final marks = await _getIdSet(db, 'bookmarks');

    return rows
        .map((r) => ContentItem.fromDbMap(
              r,
              isFavorite: favs.contains(r['id']),
              isBookmarked: marks.contains(r['id']),
            ))
        .toList();
  }

  Future<ContentItem?> getItemById(String id) async {
    final db = await database;
    final rows = await db.query('content_items', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    final favs = await _getIdSet(db, 'favorites');
    final marks = await _getIdSet(db, 'bookmarks');
    return ContentItem.fromDbMap(
      rows.first,
      isFavorite: favs.contains(id),
      isBookmarked: marks.contains(id),
    );
  }

  Future<ContentItem?> getDailyItem(ContentType type, {DateTime? forDate}) async {
    final db = await database;
    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM content_items WHERE type = ?', [type.dbValue]),
        ) ??
        0;
    if (count == 0) return null;
    final date = forDate ?? DateTime.now();
    final daySeed = date.year * 1000 + date.month * 40 + date.day;
    final offset = daySeed % count;
    final items = await getItems(type: type, limit: 1, offset: offset);
    return items.isEmpty ? null : items.first;
  }

  Future<ContentItem?> getRandomItem({ContentType? type}) async {
    final db = await database;
    final rows = await db.rawQuery(
      type == null
          ? 'SELECT * FROM content_items ORDER BY RANDOM() LIMIT 1'
          : 'SELECT * FROM content_items WHERE type = ? ORDER BY RANDOM() LIMIT 1',
      type == null ? null : [type.dbValue],
    );
    if (rows.isEmpty) return null;
    final id = rows.first['id'] as String;
    final favs = await _getIdSet(db, 'favorites');
    final marks = await _getIdSet(db, 'bookmarks');
    return ContentItem.fromDbMap(
      rows.first,
      isFavorite: favs.contains(id),
      isBookmarked: marks.contains(id),
    );
  }

  Future<List<String>> getCategoriesForType(ContentType type) async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT DISTINCT category FROM content_items WHERE type = ? ORDER BY category ASC',
      [type.dbValue],
    );
    return rows.map((r) => r['category'] as String).toList();
  }

  Future<Map<String, int>> getCatalogCounts() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT type, COUNT(*) as c FROM content_items GROUP BY type');
    final map = <String, int>{};
    for (final r in rows) {
      map[r['type'] as String] = (r['c'] as int?) ?? 0;
    }
    return map;
  }

  Future<List<Author>> getAuthors() async {
    final db = await database;
    final rows = await db.query('authors', orderBy: 'poem_count DESC, name ASC');
    return rows.map(Author.fromDbMap).toList();
  }

  Future<List<ContentSourceRecord>> getSources() async {
    final db = await database;
    final rows = await db.query('content_sources', orderBy: 'terms_status ASC, name ASC');
    return rows.map(ContentSourceRecord.fromDbMap).toList();
  }

  // --- FAVORITES / BOOKMARKS / HISTORY ---

  Future<bool> toggleFavorite(String contentId) async {
    final db = await database;
    final existing = await db.query('favorites', where: 'content_id = ?', whereArgs: [contentId]);
    if (existing.isNotEmpty) {
      await db.delete('favorites', where: 'content_id = ?', whereArgs: [contentId]);
      return false;
    } else {
      await db.insert('favorites', {
        'content_id': contentId,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
      });
      return true;
    }
  }

  Future<bool> toggleBookmark(String contentId) async {
    final db = await database;
    final existing = await db.query('bookmarks', where: 'content_id = ?', whereArgs: [contentId]);
    if (existing.isNotEmpty) {
      await db.delete('bookmarks', where: 'content_id = ?', whereArgs: [contentId]);
      return false;
    } else {
      await db.insert('bookmarks', {
        'content_id': contentId,
        'saved_at': DateTime.now().millisecondsSinceEpoch,
      });
      return true;
    }
  }

  Future<void> recordViewed(String contentId) async {
    final db = await database;
    await db.insert(
      'recently_viewed',
      {'content_id': contentId, 'viewed_at': DateTime.now().millisecondsSinceEpoch},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    // Keep last 100 entries
    await db.rawDelete('''
      DELETE FROM recently_viewed WHERE content_id NOT IN (
        SELECT content_id FROM recently_viewed ORDER BY viewed_at DESC LIMIT 100
      )
    ''');
  }

  Future<List<ContentItem>> getFavorites({ContentType? type}) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.* FROM content_items c
      INNER JOIN favorites f ON f.content_id = c.id
      ${type != null ? 'WHERE c.type = ?' : ''}
      ORDER BY f.saved_at DESC
    ''', type != null ? [type.dbValue] : null);
    final marks = await _getIdSet(db, 'bookmarks');
    return rows
        .map((r) => ContentItem.fromDbMap(r, isFavorite: true, isBookmarked: marks.contains(r['id'])))
        .toList();
  }

  Future<List<ContentItem>> getBookmarks() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.* FROM content_items c
      INNER JOIN bookmarks b ON b.content_id = c.id
      ORDER BY b.saved_at DESC
    ''');
    final favs = await _getIdSet(db, 'favorites');
    return rows
        .map((r) => ContentItem.fromDbMap(r, isFavorite: favs.contains(r['id']), isBookmarked: true))
        .toList();
  }

  Future<List<ContentItem>> getRecentlyViewed({int limit = 25}) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.* FROM content_items c
      INNER JOIN recently_viewed r ON r.content_id = c.id
      ORDER BY r.viewed_at DESC
      LIMIT ?
    ''', [limit]);
    final favs = await _getIdSet(db, 'favorites');
    final marks = await _getIdSet(db, 'bookmarks');
    return rows
        .map((r) => ContentItem.fromDbMap(
              r,
              isFavorite: favs.contains(r['id']),
              isBookmarked: marks.contains(r['id']),
            ))
        .toList();
  }

  Future<void> clearRecentlyViewed() async {
    final db = await database;
    await db.delete('recently_viewed');
  }

  // --- SEARCH HISTORY ---

  Future<void> saveSearchQuery(String query) async {
    final q = query.trim();
    if (q.isEmpty) return;
    final db = await database;
    await db.insert(
      'search_history',
      {'query': q, 'searched_at': DateTime.now().millisecondsSinceEpoch},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<String>> getSearchHistory() async {
    final db = await database;
    final rows = await db.query('search_history', orderBy: 'searched_at DESC', limit: 10);
    return rows.map((r) => r['query'] as String).toList();
  }

  Future<void> clearSearchHistory() async {
    final db = await database;
    await db.delete('search_history');
  }

  // --- COLLECTIONS ---

  Future<List<UserCollection>> getCollections() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT col.*, COUNT(ci.content_id) AS item_count
      FROM collections col
      LEFT JOIN collection_items ci ON ci.collection_id = col.id
      GROUP BY col.id
      ORDER BY col.updated_at DESC
    ''');
    return rows.map(UserCollection.fromDbMap).toList();
  }

  Future<void> createCollection(String name, {String description = ''}) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.insert('collections', {
      'id': _uuid.v4(),
      'name': name.trim(),
      'description': description.trim(),
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> deleteCollection(String id) async {
    final db = await database;
    await db.delete('collections', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> addItemToCollection(String collectionId, String contentId) async {
    final db = await database;
    await db.insert(
      'collection_items',
      {
        'collection_id': collectionId,
        'content_id': contentId,
        'added_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
    await db.update(
      'collections',
      {'updated_at': DateTime.now().millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [collectionId],
    );
  }

  Future<void> removeItemFromCollection(String collectionId, String contentId) async {
    final db = await database;
    await db.delete(
      'collection_items',
      where: 'collection_id = ? AND content_id = ?',
      whereArgs: [collectionId, contentId],
    );
  }

  Future<List<ContentItem>> getCollectionItems(String collectionId) async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT c.* FROM content_items c
      INNER JOIN collection_items ci ON ci.content_id = c.id
      WHERE ci.collection_id = ?
      ORDER BY ci.added_at DESC
    ''', [collectionId]);
    final favs = await _getIdSet(db, 'favorites');
    final marks = await _getIdSet(db, 'bookmarks');
    return rows
        .map((r) => ContentItem.fromDbMap(
              r,
              isFavorite: favs.contains(r['id']),
              isBookmarked: marks.contains(r['id']),
            ))
        .toList();
  }

  // --- WRITING DOCUMENTS ---

  Future<List<WritingDocument>> getWritingDocs({String? docType, String? search}) async {
    final db = await database;
    final where = <String>[];
    final args = <Object?>[];
    if (docType != null && docType != 'All') {
      where.add('doc_type = ?');
      args.add(docType);
    }
    if (search != null && search.trim().isNotEmpty) {
      final q = '%${search.trim().toLowerCase()}%';
      where.add('(LOWER(title) LIKE ? OR LOWER(body) LIKE ?)');
      args.addAll([q, q]);
    }
    final rows = await db.query(
      'writing_docs',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'updated_at DESC',
    );
    return rows.map(WritingDocument.fromDbMap).toList();
  }

  Future<void> upsertWritingDoc(WritingDocument doc) async {
    final db = await database;
    await db.insert('writing_docs', doc.toDbMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteWritingDoc(String id) async {
    final db = await database;
    await db.delete('writing_docs', where: 'id = ?', whereArgs: [id]);
  }

  // --- JOURNAL ---

  Future<List<JournalEntry>> getJournalEntries({String? search}) async {
    final db = await database;
    final rows = search != null && search.trim().isNotEmpty
        ? await db.query(
            'journal_entries',
            where: 'LOWER(title) LIKE ? OR LOWER(body) LIKE ? OR LOWER(gratitude) LIKE ?',
            whereArgs: List.filled(3, '%${search.trim().toLowerCase()}%'),
            orderBy: 'entry_date DESC, updated_at DESC',
          )
        : await db.query('journal_entries', orderBy: 'entry_date DESC, updated_at DESC');
    return rows.map(JournalEntry.fromDbMap).toList();
  }

  Future<void> upsertJournalEntry(JournalEntry entry) async {
    final db = await database;
    await db.insert('journal_entries', entry.toDbMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteJournalEntry(String id) async {
    final db = await database;
    await db.delete('journal_entries', where: 'id = ?', whereArgs: [id]);
  }

  // --- LETTERS & TIME CAPSULES ---

  Future<List<LetterItem>> getLetters({bool? onlyCapsules}) async {
    final db = await database;
    final rows = await db.query(
      'letters',
      where: onlyCapsules == null ? null : 'is_time_capsule = ?',
      whereArgs: onlyCapsules == null ? null : [onlyCapsules ? 1 : 0],
      orderBy: 'updated_at DESC',
    );
    return rows.map(LetterItem.fromDbMap).toList();
  }

  Future<void> upsertLetter(LetterItem letter) async {
    final db = await database;
    await db.insert('letters', letter.toDbMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteLetter(String id) async {
    final db = await database;
    await db.delete('letters', where: 'id = ?', whereArgs: [id]);
  }

  // --- STUDIO PROJECTS ---

  Future<List<StudioProjectRecord>> getStudioProjects() async {
    final db = await database;
    final rows = await db.query('studio_projects', orderBy: 'updated_at DESC');
    return rows.map(StudioProjectRecord.fromDbMap).toList();
  }

  Future<void> upsertStudioProject(StudioProjectRecord project) async {
    final db = await database;
    await db.insert('studio_projects', project.toDbMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteStudioProject(String id) async {
    final db = await database;
    await db.delete('studio_projects', where: 'id = ?', whereArgs: [id]);
  }

  // --- PRIVACY: DELETE ALL USER-CREATED WRITING ---

  Future<void> deleteAllPrivateWriting() async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('writing_docs');
      await txn.delete('journal_entries');
      await txn.delete('letters');
      await txn.delete('studio_projects');
    });
  }
}
