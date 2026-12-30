import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models/content_models.dart';
import '../../services/daily_streak_service.dart';
import '../../services/pdf_export_service.dart';
import '../../services/streak_celebration_service.dart';
import '../widgets/editorial_widgets.dart';

class WriteScreen extends ConsumerStatefulWidget {
  const WriteScreen({super.key});

  @override
  ConsumerState<WriteScreen> createState() => _WriteScreenState();
}

class _WriteScreenState extends ConsumerState<WriteScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _uuid = const Uuid();
  bool _journalUnlocked = false;
  bool _pinLockEnabled = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _checkPinPref();
  }

  Future<void> _checkPinPref() async {
    final prefs = await SharedPreferences.getInstance();
    final pin = prefs.getString('journal_pin');
    setState(() {
      _pinLockEnabled = pin != null && pin.isNotEmpty;
      _journalUnlocked = pin == null || pin.isEmpty;
    });
  }

  Future<void> _unlockJournal() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final savedPin = prefs.getString('journal_pin') ?? '';
    final controller = TextEditingController();
    final unlocked = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Enter Journal PIN'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          obscureText: true,
          maxLength: 4,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, letterSpacing: 12),
          decoration: const InputDecoration(
            labelText: '4-digit PIN',
            counterText: '',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text == savedPin),
            child: const Text('Unlock'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (unlocked == true && mounted) setState(() => _journalUnlocked = true);
    if (unlocked == false && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Incorrect PIN')));
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(dataRefreshProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Write'),
        actions: [
          IconButton(
            tooltip: 'Export Digital Book (PDF)',
            icon: const Icon(Icons.menu_book_rounded),
            onPressed: () => _exportBookDialog(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: cs.primary,
          unselectedLabelColor: cs.onSurfaceVariant,
          indicatorColor: cs.primary,
          tabs: const [
            Tab(text: 'Studio'),
            Tab(text: 'Journal'),
            Tab(text: 'Letters'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _WritingDocsTab(onNew: () => _openDocEditor(context, null)),
          _pinLockEnabled && !_journalUnlocked
              ? EmptyEditorialState(
                  icon: Icons.lock_outline_rounded,
                  title: 'Journal is Locked',
                  message:
                      'Enter your 4-digit PIN to view your private entries.',
                  actionLabel: 'Enter PIN',
                  onAction: _unlockJournal,
                )
              : _JournalTab(onNew: () => _openJournalEditor(context, null)),
          _LettersTab(
            onNew: ({bool isCapsule = false}) =>
                _openLetterEditor(context, null, isCapsule: isCapsule),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: Text(switch (_tabController.index) {
          1 => 'Entry',
          2 => 'Letter',
          _ => 'Draft',
        }),
        onPressed: () {
          if (_tabController.index == 0) {
            _openDocEditor(context, null);
          } else if (_tabController.index == 1) {
            _openJournalEditor(context, null);
          } else {
            _openLetterEditor(context, null);
          }
        },
      ),
    );
  }

  void _openDocEditor(BuildContext context, WritingDocument? existing) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WritingEditorScreen(existing: existing, uuid: _uuid),
      ),
    );
  }

  void _openJournalEditor(BuildContext context, JournalEntry? existing) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => JournalEditorScreen(existing: existing, uuid: _uuid),
      ),
    );
  }

  void _openLetterEditor(
    BuildContext context,
    LetterItem? existing, {
    bool isCapsule = false,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LetterEditorScreen(
          existing: existing,
          defaultCapsule: isCapsule,
          uuid: _uuid,
        ),
      ),
    );
  }

  Future<void> _exportBookDialog(BuildContext context) async {
    final db = ref.read(dbProvider);
    final docs = await db.getWritingDocs();
    if (!context.mounted) return;
    if (docs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Create at least one writing draft to export a Digital Book.',
          ),
        ),
      );
      return;
    }
    final titleCtrl = TextEditingController(text: 'My Flirtly Anthology');
    final authorCtrl = TextEditingController(text: '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export Digital Book (PDF)'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Combines your ${docs.length} writing drafts into a formatted A5 PDF book.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Book Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: authorCtrl,
              decoration: const InputDecoration(
                labelText: 'Author Name (optional)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final file = await PdfExportService.exportDigitalBook(
                bookTitle: titleCtrl.text.trim().isEmpty
                    ? 'My Anthology'
                    : titleCtrl.text.trim(),
                authorName: authorCtrl.text.trim(),
                chapters: docs,
              );
              await SharePlus.instance.share(
                ShareParams(
                  files: [XFile(file.path)],
                  text: 'My Flirtly Digital Book',
                ),
              );
            },
            child: const Text('Export PDF'),
          ),
        ],
      ),
    );
  }
}

class _WritingDocsTab extends ConsumerWidget {
  final VoidCallback onNew;
  const _WritingDocsTab({required this.onNew});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;
    return FutureBuilder<List<WritingDocument>>(
      future: db.getWritingDocs(),
      builder: (context, snap) {
        final docs = snap.data ?? const [];
        if (docs.isEmpty) {
          return EmptyEditorialState(
            icon: Icons.edit_note_rounded,
            title: 'Your Writing Studio',
            message: 'Draft poetry, short stories, essays, reflections, or private notes. Everything stays private on your device.',
            actionLabel: 'Start Writing',
            onAction: onNew,
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
          itemCount: docs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final d = docs[i];
            final dateStr = DateFormat('MMM d, y')
                .format(DateTime.fromMillisecondsSinceEpoch(d.updatedAt));
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      WritingEditorScreen(existing: d, uuid: const Uuid()),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: cs.primaryContainer,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            d.docType.toUpperCase(),
                            style: FlirtlyTypography.overline(
                              color: cs.primary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$dateStr · ${d.wordCount} words',
                          style: FlirtlyTypography.body(
                            size: 11.5,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      d.title,
                      style: FlirtlyTypography.section(
                        color: cs.onSurface,
                        size: 17,
                      ),
                    ),
                    if (d.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        d.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: FlirtlyTypography.body(
                          color: cs.onSurfaceVariant,
                          size: 13.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class WritingEditorScreen extends ConsumerStatefulWidget {
  final WritingDocument? existing;
  final Uuid uuid;
  const WritingEditorScreen({super.key, this.existing, required this.uuid});

  @override
  ConsumerState<WritingEditorScreen> createState() =>
      _WritingEditorScreenState();
}

class _WritingEditorScreenState extends ConsumerState<WritingEditorScreen> {
  late final String _id;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late String _docType;
  late String _folder;
  late bool _isBold;
  late bool _isItalic;
  late String _align;
  late double _fontSize;
  Timer? _autosaveTimer;
  String _status = 'Saved';
  late final int _createdAt;
  bool _hasEdited = false;
  late final Future<void> Function(WritingDocument) _saveDocument;
  late final VoidCallback _bumpRefresh;

  static const _types = [
    'thought',
    'poetry',
    'story',
    'essay',
    'reflection',
    'caption',
    'note',
  ];

  @override
  void initState() {
    super.initState();
    _saveDocument = ref.read(dbProvider).upsertWritingDoc;
    _bumpRefresh = ref.read(dataRefreshProvider.notifier).bump;
    final e = widget.existing;
    _id = e?.id ?? widget.uuid.v4();
    _createdAt = e?.createdAt ?? DateTime.now().millisecondsSinceEpoch;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _bodyCtrl = TextEditingController(text: e?.body ?? '');
    _docType = e?.docType ?? 'thought';
    _folder = e?.folder ?? 'General';
    _isBold = e?.isBold ?? false;
    _isItalic = e?.isItalic ?? false;
    _align = e?.textAlign ?? 'left';
    _fontSize = e?.fontSize ?? 17;
    _titleCtrl.addListener(_scheduleSave);
    _bodyCtrl.addListener(_scheduleSave);
  }

  void _scheduleSave() {
    _hasEdited = true;
    setState(() => _status = 'Saving...');
    _autosaveTimer?.cancel();
    _autosaveTimer = Timer(const Duration(milliseconds: 500), _saveNow);
  }

  Future<void> _saveNow() async {
    if (_titleCtrl.text.trim().isEmpty && _bodyCtrl.text.trim().isEmpty) return;
    final doc = WritingDocument(
      id: _id,
      title: _titleCtrl.text.trim().isEmpty
          ? 'Untitled'
          : _titleCtrl.text.trim(),
      body: _bodyCtrl.text,
      docType: _docType,
      folder: _folder,
      isBold: _isBold,
      isItalic: _isItalic,
      textAlign: _align,
      fontSize: _fontSize,
      createdAt: _createdAt,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await _saveDocument(doc);
    if (_hasEdited) {
      final update = await DailyStreakService.markWritingComplete();
      _hasEdited = false;
      if (update.streakIncreased) {
        await StreakCelebrationService.celebrate(update.streakCount);
      } else if (update.activityJustCompleted && !update.completedToday) {
        StreakCelebrationService.showNextStep('writing');
      }
    }
    _bumpRefresh();
    if (mounted) setState(() => _status = 'Autosaved');
  }

  @override
  void dispose() {
    _autosaveTimer?.cancel();
    _saveNow();
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final words = _bodyCtrl.text.trim().isEmpty
        ? 0
        : _bodyCtrl.text.trim().split(RegExp(r'\s+')).length;
    final chars = _bodyCtrl.text.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _status,
          style: FlirtlyTypography.label(color: cs.onSurfaceVariant, size: 13),
        ),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => SharePlus.instance.share(
              ShareParams(text: '${_titleCtrl.text}\n\n${_bodyCtrl.text}'),
            ),
          ),
          if (widget.existing != null)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Draft?'),
                    content: const Text('This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete'),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await ref.read(dbProvider).deleteWritingDoc(_id);
                  ref.read(dataRefreshProvider.notifier).bump();
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: Column(
        children: [
          // Formatting Toolbar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                DropdownButton<String>(
                  value: _docType,
                  underline: const SizedBox.shrink(),
                  items: _types
                      .map(
                        (t) => DropdownMenuItem(
                          value: t,
                          child: Text(
                            t.toUpperCase(),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _docType = v);
                      _saveNow();
                    }
                  },
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    Icons.format_bold_rounded,
                    color: _isBold ? cs.primary : cs.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() => _isBold = !_isBold);
                    _saveNow();
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.format_italic_rounded,
                    color: _isItalic ? cs.primary : cs.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() => _isItalic = !_isItalic);
                    _saveNow();
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.format_align_left_rounded,
                    color: _align == 'left' ? cs.primary : cs.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() => _align = 'left');
                    _saveNow();
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.format_align_center_rounded,
                    color: _align == 'center'
                        ? cs.primary
                        : cs.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() => _align = 'center');
                    _saveNow();
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.remove_circle_outline,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() => _fontSize = (_fontSize - 1).clamp(13, 28));
                    _saveNow();
                  },
                ),
                Text(
                  '${_fontSize.round()}',
                  style: FlirtlyTypography.label(color: cs.onSurfaceVariant),
                ),
                IconButton(
                  icon: Icon(
                    Icons.add_circle_outline,
                    size: 20,
                    color: cs.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() => _fontSize = (_fontSize + 1).clamp(13, 28));
                    _saveNow();
                  },
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Title...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                  style: FlirtlyTypography.title(color: cs.onSurface, size: 26),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _bodyCtrl,
                  maxLines: null,
                  minLines: 14,
                  textAlign: _align == 'center'
                      ? TextAlign.center
                      : TextAlign.left,
                  decoration: const InputDecoration(
                    hintText: 'Begin writing your thoughts, poem, or story...',
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    filled: false,
                  ),
                  style: TextStyle(
                    fontFamily: FlirtlyTypography.serifFamily,
                    fontSize: _fontSize,
                    height: 1.65,
                    fontWeight: _isBold ? FontWeight.w700 : FontWeight.w400,
                    fontStyle: _isItalic ? FontStyle.italic : FontStyle.normal,
                    color: cs.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLow,
              border: Border(top: BorderSide(color: cs.outline)),
            ),
            child: Row(
              children: [
                Text(
                  '$words words · $chars characters',
                  style: FlirtlyTypography.label(
                    color: cs.onSurfaceVariant,
                    size: 11.5,
                  ),
                ),
                const Spacer(),
                const Icon(Icons.lock_outline_rounded, size: 14),
                const SizedBox(width: 4),
                Text(
                  'Private local storage',
                  style: FlirtlyTypography.label(
                    color: cs.onSurfaceVariant,
                    size: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JournalTab extends ConsumerWidget {
  final VoidCallback onNew;
  const _JournalTab({required this.onNew});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;
    return FutureBuilder<List<JournalEntry>>(
      future: db.getJournalEntries(),
      builder: (context, snap) {
        final entries = snap.data ?? const [];
        if (entries.isEmpty) {
          return EmptyEditorialState(
            icon: Icons.book_outlined,
            title: 'Your Private Journal',
            message: 'Record daily reflections, moods, and gratitude notes. Entries never leave your device.',
            actionLabel: 'New Entry',
            onAction: onNew,
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
          itemCount: entries.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final e = entries[i];
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      JournalEditorScreen(existing: e, uuid: const Uuid()),
                ),
              ),
              child: Container(
                padding: const EdgeInsets.all(16),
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
                        Text(
                          e.entryDate,
                          style: FlirtlyTypography.label(
                            color: cs.primary,
                            size: 12,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '· ${e.mood}',
                          style: FlirtlyTypography.label(
                            color: cs.onSurfaceVariant,
                            size: 11.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      e.title,
                      style: FlirtlyTypography.section(
                        color: cs.onSurface,
                        size: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: FlirtlyTypography.body(
                        color: cs.onSurfaceVariant,
                        size: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class JournalEditorScreen extends ConsumerStatefulWidget {
  final JournalEntry? existing;
  final Uuid uuid;
  const JournalEditorScreen({super.key, this.existing, required this.uuid});

  @override
  ConsumerState<JournalEditorScreen> createState() =>
      _JournalEditorScreenState();
}

class _JournalEditorScreenState extends ConsumerState<JournalEditorScreen> {
  late final String _id;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late final TextEditingController _gratitudeCtrl;
  late String _mood;
  late String _date;
  late final int _createdAt;
  static const _moods = [
    'Calm',
    'Grateful',
    'Hopeful',
    'Happy',
    'Tender',
    'Reflective',
    'Anxious',
    'Sad',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _id = e?.id ?? widget.uuid.v4();
    _createdAt = e?.createdAt ?? DateTime.now().millisecondsSinceEpoch;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _bodyCtrl = TextEditingController(text: e?.body ?? '');
    _gratitudeCtrl = TextEditingController(text: e?.gratitude ?? '');
    _mood = e?.mood ?? 'Calm';
    _date = e?.entryDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  Future<void> _save() async {
    final entry = JournalEntry(
      id: _id,
      entryDate: _date,
      title: _titleCtrl.text.trim().isEmpty
          ? 'Daily Reflection'
          : _titleCtrl.text.trim(),
      body: _bodyCtrl.text,
      mood: _mood,
      gratitude: _gratitudeCtrl.text,
      createdAt: _createdAt,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    await ref.read(dbProvider).upsertJournalEntry(entry);
    if (_titleCtrl.text.trim().isNotEmpty ||
        _bodyCtrl.text.trim().isNotEmpty ||
        _gratitudeCtrl.text.trim().isNotEmpty) {
      final update = await DailyStreakService.markWritingComplete();
      if (update.streakIncreased) {
        await StreakCelebrationService.celebrate(update.streakCount);
      } else if (update.activityJustCompleted && !update.completedToday) {
        StreakCelebrationService.showNextStep('writing');
      }
    }
    ref.read(dataRefreshProvider.notifier).bump();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_date),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                await ref.read(dbProvider).deleteJournalEntry(_id);
                ref.read(dataRefreshProvider.notifier).bump();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _moods
                .map(
                  (m) => ChoiceChip(
                    label: Text(m, style: const TextStyle(fontSize: 12)),
                    selected: _mood == m,
                    onSelected: (_) => setState(() => _mood = m),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Entry Title'),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _bodyCtrl,
            maxLines: null,
            minLines: 8,
            decoration: const InputDecoration(
              labelText: 'How are you feeling today?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _gratitudeCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Gratitude note (optional)',
            ),
          ),
        ],
      ),
    );
  }
}

class _LettersTab extends ConsumerWidget {
  final void Function({bool isCapsule}) onNew;
  const _LettersTab({required this.onNew});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;
    return FutureBuilder<List<LetterItem>>(
      future: db.getLetters(),
      builder: (context, snap) {
        final letters = snap.data ?? const [];
        if (letters.isEmpty) {
          return EmptyEditorialState(
            icon: Icons.mail_outline_rounded,
            title: 'Letter Studio & Time Capsule',
            message: 'Write love letters, apology letters, thank-you notes, or seal a letter for your future self.',
            actionLabel: 'Write a Letter',
            onAction: () => onNew(),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
          itemCount: letters.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final l = letters[i];
            final locked = l.isLocked;
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: locked
                  ? () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Time Capsule sealed until ${l.openDate}',
                        ),
                      ),
                    )
                  : () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            LetterEditorScreen(existing: l, uuid: const Uuid()),
                      ),
                    ),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.outline),
                ),
                child: Row(
                  children: [
                    Icon(
                      locked
                          ? Icons.lock_clock_outlined
                          : Icons.mail_outline_rounded,
                      color: cs.primary,
                      size: 26,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l.title,
                            style: FlirtlyTypography.section(
                              color: cs.onSurface,
                              size: 17,
                            ),
                          ),
                          Text(
                            locked
                                ? 'Time Capsule · Opens ${l.openDate}'
                                : '${l.letterType}${l.recipient.isNotEmpty ? " · To ${l.recipient}" : ""}',
                            style: FlirtlyTypography.label(
                              color: cs.onSurfaceVariant,
                              size: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class LetterEditorScreen extends ConsumerStatefulWidget {
  final LetterItem? existing;
  final bool defaultCapsule;
  final Uuid uuid;
  const LetterEditorScreen({
    super.key,
    this.existing,
    this.defaultCapsule = false,
    required this.uuid,
  });

  @override
  ConsumerState<LetterEditorScreen> createState() => _LetterEditorScreenState();
}

class _LetterEditorScreenState extends ConsumerState<LetterEditorScreen> {
  late final String _id;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _recipientCtrl;
  late final TextEditingController _bodyCtrl;
  late final TextEditingController _sigCtrl;
  late String _letterType;
  late String _paperStyle;
  late bool _isCapsule;
  String? _openDate;
  late final int _createdAt;

  static const _types = [
    'Love Letter',
    'Apology Letter',
    'Thank-You Letter',
    'Birthday Letter',
    'Anniversary Letter',
    'Friendship Letter',
    'Letter to Yourself',
    'Future Self',
    'Unsent Letter',
    'Goodbye Letter',
  ];

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _id = e?.id ?? widget.uuid.v4();
    _createdAt = e?.createdAt ?? DateTime.now().millisecondsSinceEpoch;
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _recipientCtrl = TextEditingController(text: e?.recipient ?? '');
    _bodyCtrl = TextEditingController(text: e?.body ?? '');
    _sigCtrl = TextEditingController(text: e?.signature ?? '');
    _letterType =
        e?.letterType ??
        (widget.defaultCapsule ? 'Future Self' : 'Love Letter');
    _paperStyle = e?.paperStyle ?? 'cream';
    _isCapsule = e?.isTimeCapsule ?? widget.defaultCapsule;
    _openDate = e?.openDate;
  }

  LetterItem _buildModel() => LetterItem(
    id: _id,
    letterType: _letterType,
    recipient: _recipientCtrl.text.trim(),
    title: _titleCtrl.text.trim().isEmpty
        ? _letterType
        : _titleCtrl.text.trim(),
    body: _bodyCtrl.text,
    signature: _sigCtrl.text.trim(),
    paperStyle: _paperStyle,
    isTimeCapsule: _isCapsule,
    openDate: _openDate,
    createdAt: _createdAt,
    updatedAt: DateTime.now().millisecondsSinceEpoch,
  );

  Future<void> _save() async {
    final letter = _buildModel();
    await ref.read(dbProvider).upsertLetter(letter);
    if (letter.body.trim().isNotEmpty) {
      final update = await DailyStreakService.markWritingComplete();
      if (update.streakIncreased) {
        await StreakCelebrationService.celebrate(update.streakCount);
      } else if (update.activityJustCompleted && !update.completedToday) {
        StreakCelebrationService.showNextStep('writing');
      }
    }
    ref.read(dataRefreshProvider.notifier).bump();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Letter saved privately')));
      Navigator.pop(context);
    }
  }

  Future<void> _exportPdf() async {
    final file = await PdfExportService.exportLetter(_buildModel());
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path)], text: 'Letter from Flirtly'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Letter Studio'),
        actions: [
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: _exportPdf,
          ),
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                await ref.read(dbProvider).deleteLetter(_id);
                ref.read(dataRefreshProvider.notifier).bump();
                if (context.mounted) Navigator.pop(context);
              },
            ),
          TextButton(onPressed: _save, child: const Text('Save')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          DropdownButtonFormField<String>(
            initialValue: _letterType,
            decoration: const InputDecoration(labelText: 'Letter Type'),
            items: _types
                .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                .toList(),
            onChanged: (v) => setState(() => _letterType = v ?? _letterType),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _recipientCtrl,
            decoration: const InputDecoration(
              labelText: 'Recipient (optional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyCtrl,
            maxLines: null,
            minLines: 8,
            decoration: const InputDecoration(
              labelText: 'Your letter...',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _sigCtrl,
            decoration: const InputDecoration(labelText: 'Signature'),
          ),
          const SizedBox(height: 16),
          Text(
            'Paper Style',
            style: FlirtlyTypography.label(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['cream', 'rose', 'parchment', 'blush']
                .map(
                  (p) => ChoiceChip(
                    label: Text(
                      p.toUpperCase(),
                      style: const TextStyle(fontSize: 11),
                    ),
                    selected: _paperStyle == p,
                    onSelected: (_) => setState(() => _paperStyle = p),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Seal as Time Capsule'),
            subtitle: Text(
              _openDate != null
                  ? 'Opens on $_openDate'
                  : 'Choose a future opening date',
            ),
            value: _isCapsule,
            onChanged: (v) async {
              setState(() => _isCapsule = v);
              if (v && _openDate == null) {
                final picked = await showDatePicker(
                  context: context,
                  firstDate: DateTime.now().add(const Duration(days: 1)),
                  lastDate: DateTime.now().add(const Duration(days: 3650)),
                  initialDate: DateTime.now().add(const Duration(days: 30)),
                );
                if (picked != null) {
                  setState(
                    () => _openDate = DateFormat('yyyy-MM-dd').format(picked),
                  );
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
