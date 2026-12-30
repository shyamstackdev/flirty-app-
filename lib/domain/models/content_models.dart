import 'dart:convert';

enum ContentType {
  quote('quote', 'Quotes'),
  poem('poem', 'Poetry'),
  flirtLine('flirt_line', 'Flirty Lines'),
  romanticMessage('romantic_message', 'Messages'),
  prompt('prompt', 'Writing Prompts'),
  affirmation('affirmation', 'Affirmations');

  final String dbValue;
  final String label;
  const ContentType(this.dbValue, this.label);

  static ContentType fromDb(String v) =>
      ContentType.values.firstWhere((e) => e.dbValue == v, orElse: () => ContentType.quote);
}

class ContentItem {
  final String id;
  final ContentType type;
  final String? title;
  final String body;
  final String? authorName;
  final String? authorId;
  final String category;
  final String mood;
  final List<String> tags;
  final String sourceName;
  final String? sourceUrl;
  final String rightsStatus;
  final String license;
  final String attribution;
  final String verifiedAt;
  final bool isFavorite;
  final bool isBookmarked;
  final int lineCount;

  const ContentItem({
    required this.id,
    required this.type,
    this.title,
    required this.body,
    this.authorName,
    this.authorId,
    required this.category,
    this.mood = 'Romantic',
    this.tags = const [],
    this.sourceName = 'Flirtly Original',
    this.sourceUrl,
    this.rightsStatus = 'original',
    this.license = 'Original work created for Flirtly',
    this.attribution = 'Flirtly Original',
    this.verifiedAt = '2026-12-30',
    this.isFavorite = false,
    this.isBookmarked = false,
    this.lineCount = 1,
  });

  bool get canExport =>
      rightsStatus == 'public_domain_verified' ||
      rightsStatus == 'original' ||
      rightsStatus == 'license_granted';

  String get displayLength {
    final len = body.length;
    if (len < 90) return 'Short';
    if (len < 240) return 'Medium';
    return 'Long';
  }

  Map<String, Object?> toDbMap() => {
        'id': id,
        'type': type.dbValue,
        'title': title,
        'body': body,
        'author_name': authorName,
        'author_id': authorId,
        'category': category,
        'mood': mood,
        'tags_json': jsonEncode(tags),
        'source_name': sourceName,
        'source_url': sourceUrl,
        'rights_status': rightsStatus,
        'license': license,
        'attribution': attribution,
        'verified_at': verifiedAt,
        'line_count': lineCount,
        'pack_version': '1.0.0',
        'language': 'en',
      };

  factory ContentItem.fromDbMap(
    Map<String, Object?> map, {
    bool isFavorite = false,
    bool isBookmarked = false,
  }) {
    List<String> parsedTags = const [];
    final raw = map['tags_json'] as String?;
    if (raw != null && raw.isNotEmpty) {
      try {
        parsedTags = (jsonDecode(raw) as List).map((e) => e.toString()).toList();
      } catch (_) {}
    }
    return ContentItem(
      id: map['id'] as String,
      type: ContentType.fromDb(map['type'] as String),
      title: map['title'] as String?,
      body: map['body'] as String,
      authorName: map['author_name'] as String?,
      authorId: map['author_id'] as String?,
      category: (map['category'] as String?) ?? 'General',
      mood: (map['mood'] as String?) ?? 'Thoughtful',
      tags: parsedTags,
      sourceName: (map['source_name'] as String?) ?? 'Flirtly Original',
      sourceUrl: map['source_url'] as String?,
      rightsStatus: (map['rights_status'] as String?) ?? 'original',
      license: (map['license'] as String?) ?? 'Original work',
      attribution: (map['attribution'] as String?) ?? 'Flirtly Original',
      verifiedAt: (map['verified_at'] as String?) ?? '2026-12-30',
      lineCount: (map['line_count'] as int?) ?? 1,
      isFavorite: isFavorite,
      isBookmarked: isBookmarked,
    );
  }
}

class Author {
  final String id;
  final String name;
  final String nationality;
  final String lifespan;
  final String biography;
  final String literaryBackground;
  final String? sourceUrl;
  final int poemCount;

  const Author({
    required this.id,
    required this.name,
    required this.nationality,
    required this.lifespan,
    required this.biography,
    required this.literaryBackground,
    this.sourceUrl,
    this.poemCount = 0,
  });

  factory Author.fromDbMap(Map<String, Object?> map) => Author(
        id: map['id'] as String,
        name: map['name'] as String,
        nationality: (map['nationality'] as String?) ?? 'Unknown',
        lifespan: (map['lifespan'] as String?) ?? '',
        biography: (map['biography'] as String?) ?? '',
        literaryBackground: (map['literary_background'] as String?) ?? '',
        sourceUrl: map['source_url'] as String?,
        poemCount: (map['poem_count'] as int?) ?? 0,
      );

  Map<String, Object?> toDbMap() => {
        'id': id,
        'name': name,
        'nationality': nationality,
        'lifespan': lifespan,
        'biography': biography,
        'literary_background': literaryBackground,
        'source_url': sourceUrl,
        'poem_count': poemCount,
      };
}

class UserCollection {
  final String id;
  final String name;
  final String description;
  final int itemCount;
  final int createdAt;
  final int updatedAt;

  const UserCollection({
    required this.id,
    required this.name,
    this.description = '',
    this.itemCount = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserCollection.fromDbMap(Map<String, Object?> map) => UserCollection(
        id: map['id'] as String,
        name: map['name'] as String,
        description: (map['description'] as String?) ?? '',
        itemCount: (map['item_count'] as int?) ?? 0,
        createdAt: (map['created_at'] as int?) ?? 0,
        updatedAt: (map['updated_at'] as int?) ?? 0,
      );
}

class WritingDocument {
  final String id;
  final String title;
  final String body;
  final String docType; // poetry, story, essay, thought, reflection, caption, note
  final String folder;
  final bool isBold;
  final bool isItalic;
  final String textAlign; // left, center, right
  final double fontSize;
  final double lineSpacing;
  final String fontFamily;
  final int createdAt;
  final int updatedAt;

  const WritingDocument({
    required this.id,
    required this.title,
    required this.body,
    this.docType = 'thought',
    this.folder = 'General',
    this.isBold = false,
    this.isItalic = false,
    this.textAlign = 'left',
    this.fontSize = 17,
    this.lineSpacing = 1.6,
    this.fontFamily = 'serif',
    required this.createdAt,
    required this.updatedAt,
  });

  int get wordCount {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return 0;
    return trimmed.split(RegExp(r'\s+')).length;
  }

  int get charCount => body.length;

  Map<String, Object?> toDbMap() => {
        'id': id,
        'title': title,
        'body': body,
        'doc_type': docType,
        'folder': folder,
        'is_bold': isBold ? 1 : 0,
        'is_italic': isItalic ? 1 : 0,
        'text_align': textAlign,
        'font_size': fontSize,
        'line_spacing': lineSpacing,
        'font_family': fontFamily,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory WritingDocument.fromDbMap(Map<String, Object?> map) => WritingDocument(
        id: map['id'] as String,
        title: (map['title'] as String?) ?? 'Untitled',
        body: (map['body'] as String?) ?? '',
        docType: (map['doc_type'] as String?) ?? 'thought',
        folder: (map['folder'] as String?) ?? 'General',
        isBold: ((map['is_bold'] as int?) ?? 0) == 1,
        isItalic: ((map['is_italic'] as int?) ?? 0) == 1,
        textAlign: (map['text_align'] as String?) ?? 'left',
        fontSize: ((map['font_size'] as num?) ?? 17).toDouble(),
        lineSpacing: ((map['line_spacing'] as num?) ?? 1.6).toDouble(),
        fontFamily: (map['font_family'] as String?) ?? 'serif',
        createdAt: (map['created_at'] as int?) ?? 0,
        updatedAt: (map['updated_at'] as int?) ?? 0,
      );
}

class JournalEntry {
  final String id;
  final String entryDate; // YYYY-MM-DD
  final String title;
  final String body;
  final String mood;
  final String gratitude;
  final String entryPeriod; // morning, evening, daily, memory
  final int createdAt;
  final int updatedAt;

  const JournalEntry({
    required this.id,
    required this.entryDate,
    required this.title,
    required this.body,
    this.mood = 'Calm',
    this.gratitude = '',
    this.entryPeriod = 'daily',
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, Object?> toDbMap() => {
        'id': id,
        'entry_date': entryDate,
        'title': title,
        'body': body,
        'mood': mood,
        'gratitude': gratitude,
        'entry_period': entryPeriod,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory JournalEntry.fromDbMap(Map<String, Object?> map) => JournalEntry(
        id: map['id'] as String,
        entryDate: (map['entry_date'] as String?) ?? '',
        title: (map['title'] as String?) ?? '',
        body: (map['body'] as String?) ?? '',
        mood: (map['mood'] as String?) ?? 'Calm',
        gratitude: (map['gratitude'] as String?) ?? '',
        entryPeriod: (map['entry_period'] as String?) ?? 'daily',
        createdAt: (map['created_at'] as int?) ?? 0,
        updatedAt: (map['updated_at'] as int?) ?? 0,
      );
}

class LetterItem {
  final String id;
  final String letterType;
  final String recipient;
  final String title;
  final String body;
  final String signature;
  final String paperStyle; // cream, rose, parchment, charcoal, blush
  final String fontStyle; // serif, sans, cursive
  final bool isTimeCapsule;
  final String? openDate; // YYYY-MM-DD
  final int createdAt;
  final int updatedAt;

  const LetterItem({
    required this.id,
    required this.letterType,
    this.recipient = '',
    required this.title,
    required this.body,
    this.signature = '',
    this.paperStyle = 'cream',
    this.fontStyle = 'serif',
    this.isTimeCapsule = false,
    this.openDate,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isLocked {
    if (!isTimeCapsule || openDate == null || openDate!.isEmpty) return false;
    final target = DateTime.tryParse(openDate!);
    if (target == null) return false;
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    return target.isAfter(todayOnly);
  }

  Map<String, Object?> toDbMap() => {
        'id': id,
        'letter_type': letterType,
        'recipient': recipient,
        'title': title,
        'body': body,
        'signature': signature,
        'paper_style': paperStyle,
        'font_style': fontStyle,
        'is_time_capsule': isTimeCapsule ? 1 : 0,
        'open_date': openDate,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  factory LetterItem.fromDbMap(Map<String, Object?> map) => LetterItem(
        id: map['id'] as String,
        letterType: (map['letter_type'] as String?) ?? 'Love Letter',
        recipient: (map['recipient'] as String?) ?? '',
        title: (map['title'] as String?) ?? 'Untitled Letter',
        body: (map['body'] as String?) ?? '',
        signature: (map['signature'] as String?) ?? '',
        paperStyle: (map['paper_style'] as String?) ?? 'cream',
        fontStyle: (map['font_style'] as String?) ?? 'serif',
        isTimeCapsule: ((map['is_time_capsule'] as int?) ?? 0) == 1,
        openDate: map['open_date'] as String?,
        createdAt: (map['created_at'] as int?) ?? 0,
        updatedAt: (map['updated_at'] as int?) ?? 0,
      );
}

class StudioProjectRecord {
  final String id;
  final String title;
  final String? sourceContentId;
  final String designJson;
  final int updatedAt;

  const StudioProjectRecord({
    required this.id,
    required this.title,
    this.sourceContentId,
    required this.designJson,
    required this.updatedAt,
  });

  Map<String, Object?> toDbMap() => {
        'id': id,
        'title': title,
        'source_content_id': sourceContentId,
        'design_json': designJson,
        'updated_at': updatedAt,
      };

  factory StudioProjectRecord.fromDbMap(Map<String, Object?> map) => StudioProjectRecord(
        id: map['id'] as String,
        title: (map['title'] as String?) ?? 'Quote Design',
        sourceContentId: map['source_content_id'] as String?,
        designJson: (map['design_json'] as String?) ?? '{}',
        updatedAt: (map['updated_at'] as int?) ?? 0,
      );
}

class ContentSourceRecord {
  final String id;
  final String name;
  final String url;
  final String termsStatus;
  final String license;
  final String notes;
  final String verifiedAt;

  const ContentSourceRecord({
    required this.id,
    required this.name,
    required this.url,
    required this.termsStatus,
    required this.license,
    required this.notes,
    required this.verifiedAt,
  });

  factory ContentSourceRecord.fromDbMap(Map<String, Object?> map) => ContentSourceRecord(
        id: map['id'] as String,
        name: map['name'] as String,
        url: map['url'] as String,
        termsStatus: map['terms_status'] as String,
        license: map['license'] as String,
        notes: map['notes'] as String,
        verifiedAt: map['verified_at'] as String,
      );
}
