import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:uuid/uuid.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../data/seed/studio_templates.dart';
import '../../domain/models/content_models.dart';

class _StudioState {
  final String text;
  final String author;
  final double aspectRatio;
  final Color bgColor;
  final Color? gradientEnd;
  final Color textColor;
  final Color accentColor;
  final String fontFamily;
  final double fontSize;
  final double letterSpacing;
  final double lineHeight;
  final bool italic;
  final bool bold;
  final TextAlign align;
  final bool hasBorder;
  final bool hasQuoteMarks;
  final bool showWatermark;
  final Offset offset;
  final String? bgImagePath;

  const _StudioState({
    required this.text,
    required this.author,
    this.aspectRatio = 1.0,
    this.bgColor = FlirtlyColors.warmCream,
    this.gradientEnd,
    this.textColor = FlirtlyColors.primaryText,
    this.accentColor = FlirtlyColors.burgundy,
    this.fontFamily = 'serif',
    this.fontSize = 24,
    this.letterSpacing = 0.2,
    this.lineHeight = 1.48,
    this.italic = false,
    this.bold = false,
    this.align = TextAlign.center,
    this.hasBorder = true,
    this.hasQuoteMarks = true,
    this.showWatermark = true,
    this.offset = Offset.zero,
    this.bgImagePath,
  });

  _StudioState copyWith({
    String? text,
    String? author,
    double? aspectRatio,
    Color? bgColor,
    Color? gradientEnd,
    bool clearGradient = false,
    Color? textColor,
    Color? accentColor,
    String? fontFamily,
    double? fontSize,
    double? letterSpacing,
    double? lineHeight,
    bool? italic,
    bool? bold,
    TextAlign? align,
    bool? hasBorder,
    bool? hasQuoteMarks,
    bool? showWatermark,
    Offset? offset,
    String? bgImagePath,
    bool clearImage = false,
  }) =>
      _StudioState(
        text: text ?? this.text,
        author: author ?? this.author,
        aspectRatio: aspectRatio ?? this.aspectRatio,
        bgColor: bgColor ?? this.bgColor,
        gradientEnd: clearGradient ? null : (gradientEnd ?? this.gradientEnd),
        textColor: textColor ?? this.textColor,
        accentColor: accentColor ?? this.accentColor,
        fontFamily: fontFamily ?? this.fontFamily,
        fontSize: fontSize ?? this.fontSize,
        letterSpacing: letterSpacing ?? this.letterSpacing,
        lineHeight: lineHeight ?? this.lineHeight,
        italic: italic ?? this.italic,
        bold: bold ?? this.bold,
        align: align ?? this.align,
        hasBorder: hasBorder ?? this.hasBorder,
        hasQuoteMarks: hasQuoteMarks ?? this.hasQuoteMarks,
        showWatermark: showWatermark ?? this.showWatermark,
        offset: offset ?? this.offset,
        bgImagePath: clearImage ? null : (bgImagePath ?? this.bgImagePath),
      );
}

class StudioScreen extends ConsumerStatefulWidget {
  const StudioScreen({super.key});

  @override
  ConsumerState<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends ConsumerState<StudioScreen> {
  final _canvasKey = GlobalKey();
  final _uuid = const Uuid();
  late _StudioState _state;
  final List<_StudioState> _undoStack = [];
  final List<_StudioState> _redoStack = [];
  int _toolTab = 0; // 0: Templates, 1: Text, 2: Style, 3: Canvas
  String _selectedTheme = 'All';
  bool _exporting = false;

  static const _swatches = [
    Color(0xFFFAF5EF),
    Color(0xFFFFFFFF),
    Color(0xFFF4E4E6),
    Color(0xFFE8C7CC),
    Color(0xFF722C42),
    Color(0xFF512335),
    Color(0xFF292329),
    Color(0xFF1F2B25),
    Color(0xFF1B2432),
    Color(0xFFEEE3CF),
  ];

  @override
  void initState() {
    super.initState();
    _state = const _StudioState(
      text: 'Some people arrive like weather and stay like a season you never want to leave.',
      author: 'Flirtly',
    );
  }

  void _pushState(_StudioState next) {
    _undoStack.add(_state);
    if (_undoStack.length > 30) _undoStack.removeAt(0);
    _redoStack.clear();
    setState(() => _state = next);
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(_state);
    setState(() => _state = _undoStack.removeLast());
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(_state);
    setState(() => _state = _redoStack.removeLast());
  }

  void _applyTemplate(StudioTemplate t) {
    _pushState(_state.copyWith(
      bgColor: t.bgColor,
      gradientEnd: t.gradientEnd,
      clearGradient: t.gradientEnd == null,
      textColor: t.textColor,
      accentColor: t.accentColor,
      fontFamily: t.fontFamily,
      fontSize: t.fontSize,
      align: t.textAlign,
      italic: t.italic,
      hasBorder: t.hasBorder,
      hasQuoteMarks: t.hasQuoteMarks,
      letterSpacing: t.letterSpacing,
      lineHeight: t.lineHeight,
      clearImage: true,
    ));
  }

  Future<void> _pickBackgroundImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1800);
    if (file != null) {
      _pushState(_state.copyWith(bgImagePath: file.path, textColor: Colors.white));
    }
  }

  Future<void> _saveProject() async {
    final jsonMap = {
      'text': _state.text,
      'author': _state.author,
      'aspectRatio': _state.aspectRatio,
      'bgColor': _state.bgColor.toARGB32(),
      'textColor': _state.textColor.toARGB32(),
      'fontFamily': _state.fontFamily,
      'fontSize': _state.fontSize,
    };
    await ref.read(dbProvider).upsertStudioProject(StudioProjectRecord(
          id: _uuid.v4(),
          title: _state.text.length > 28 ? '${_state.text.substring(0, 28)}...' : _state.text,
          designJson: jsonEncode(jsonMap),
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        ));
    ref.read(dataRefreshProvider.notifier).bump();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Design saved to My Library')),
      );
    }
  }

  Future<void> _exportAndShare() async {
    setState(() => _exporting = true);
    try {
      final boundary = _canvasKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/flirtly_quote_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File(path);
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], text: 'Created with Flirtly'),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _editTextDialog() {
    final textCtrl = TextEditingController(text: _state.text);
    final authorCtrl = TextEditingController(text: _state.author);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Quote Text'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: textCtrl,
              maxLines: 5,
              decoration: const InputDecoration(labelText: 'Quote or lines'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: authorCtrl,
              decoration: const InputDecoration(labelText: 'Attribution / Author'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              _pushState(_state.copyWith(text: textCtrl.text.trim(), author: authorCtrl.text.trim()));
              Navigator.pop(ctx);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefill = ref.watch(studioPrefillProvider);
    if (prefill != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pushState(_state.copyWith(text: prefill.text, author: prefill.author, offset: Offset.zero));
        ref.read(studioPrefillProvider.notifier).clear();
      });
    }

    final cs = Theme.of(context).colorScheme;
    final themes = ['All', ...kStudioTemplates.map((t) => t.theme).toSet()];
    final visibleTemplates = _selectedTheme == 'All'
        ? kStudioTemplates
        : kStudioTemplates.where((t) => t.theme == _selectedTheme).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quote Studio'),
        actions: [
          IconButton(tooltip: 'Undo', icon: const Icon(Icons.undo_rounded, size: 20), onPressed: _undoStack.isEmpty ? null : _undo),
          IconButton(tooltip: 'Redo', icon: const Icon(Icons.redo_rounded, size: 20), onPressed: _redoStack.isEmpty ? null : _redo),
          IconButton(tooltip: 'Save Project', icon: const Icon(Icons.save_outlined, size: 20), onPressed: _saveProject),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: ElevatedButton.icon(
              onPressed: _exporting ? null : _exportAndShare,
              icon: _exporting
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.ios_share_rounded, size: 16),
              label: const Text('Export'),
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Live Canvas Preview Area
          Expanded(
            flex: 5,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: AspectRatio(
                  aspectRatio: _state.aspectRatio,
                  child: RepaintBoundary(
                    key: _canvasKey,
                    child: GestureDetector(
                      onPanUpdate: (d) => setState(() => _state = _state.copyWith(offset: _state.offset + d.delta)),
                      onDoubleTap: _editTextDialog,
                      child: Container(
                        decoration: BoxDecoration(
                          color: _state.bgColor,
                          gradient: _state.gradientEnd != null
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [_state.bgColor, _state.gradientEnd!],
                                )
                              : null,
                          image: _state.bgImagePath != null
                              ? DecorationImage(
                                  image: FileImage(File(_state.bgImagePath!)),
                                  fit: BoxFit.cover,
                                  colorFilter: ColorFilter.mode(
                                    Colors.black.withValues(alpha: 0.42),
                                    BlendMode.darken,
                                  ),
                                )
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Container(
                          decoration: _state.hasBorder
                              ? BoxDecoration(
                                  border: Border.all(
                                    color: _state.accentColor.withValues(alpha: 0.45),
                                    width: 1,
                                  ),
                                )
                              : null,
                          padding: const EdgeInsets.all(22),
                          child: Stack(
                            children: [
                              Center(
                                child: Transform.translate(
                                  offset: _state.offset,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(maxWidth: 190),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: _state.align == TextAlign.left
                                            ? CrossAxisAlignment.start
                                            : (_state.align == TextAlign.right ? CrossAxisAlignment.end : CrossAxisAlignment.center),
                                        children: [
                                          if (_state.hasQuoteMarks)
                                            Text(
                                              '“',
                                              style: TextStyle(
                                                fontFamily: 'serif',
                                                fontSize: 42,
                                                height: 0.7,
                                                color: _state.accentColor.withValues(alpha: 0.65),
                                              ),
                                            ),
                                          Text(
                                            _state.text,
                                            textAlign: _state.align,
                                            style: TextStyle(
                                              fontFamily: _state.fontFamily,
                                              fontSize: _state.fontSize,
                                              height: _state.lineHeight,
                                              letterSpacing: _state.letterSpacing,
                                              fontStyle: _state.italic ? FontStyle.italic : FontStyle.normal,
                                              fontWeight: _state.bold ? FontWeight.w700 : FontWeight.w400,
                                              color: _state.textColor,
                                            ),
                                          ),
                                          if (_state.author.isNotEmpty) ...[
                                            const SizedBox(height: 14),
                                            Text(
                                              '— ${_state.author}',
                                              textAlign: _state.align,
                                              style: TextStyle(
                                                fontFamily: 'sans-serif',
                                                fontSize: 12.5,
                                                letterSpacing: 1.0,
                                                color: _state.accentColor,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (_state.showWatermark)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: Text(
                                    'FLIRTLY',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'serif',
                                      fontSize: 9.5,
                                      letterSpacing: 2.5,
                                      color: _state.textColor.withValues(alpha: 0.4),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Editor Tool Panel
          Container(
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              border: Border(top: BorderSide(color: cs.outline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tool Tab Bar
                Row(
                  children: [
                    _ToolTab('Templates (${kStudioTemplates.length})', Icons.dashboard_outlined, _toolTab == 0, () => setState(() => _toolTab = 0)),
                    _ToolTab('Text', Icons.text_fields_rounded, _toolTab == 1, () => setState(() => _toolTab = 1)),
                    _ToolTab('Style', Icons.palette_outlined, _toolTab == 2, () => setState(() => _toolTab = 2)),
                    _ToolTab('Canvas', Icons.aspect_ratio_rounded, _toolTab == 3, () => setState(() => _toolTab = 3)),
                  ],
                ),
                const Divider(),
                SizedBox(
                  height: 190,
                  child: switch (_toolTab) {
                    0 => Column(
                        children: [
                          SizedBox(
                            height: 38,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              itemCount: themes.length,
                              itemBuilder: (context, i) {
                                final th = themes[i];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(th, style: const TextStyle(fontSize: 11)),
                                    selected: _selectedTheme == th,
                                    onSelected: (_) => setState(() => _selectedTheme = th),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                );
                              },
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                              itemCount: visibleTemplates.length,
                              itemBuilder: (context, i) {
                                final t = visibleTemplates[i];
                                return GestureDetector(
                                  onTap: () => _applyTemplate(t),
                                  child: Container(
                                    width: 108,
                                    margin: const EdgeInsets.only(right: 10),
                                    decoration: BoxDecoration(
                                      color: t.bgColor,
                                      gradient: t.gradientEnd != null
                                          ? LinearGradient(colors: [t.bgColor, t.gradientEnd!])
                                          : null,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: cs.outline),
                                    ),
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text('Aa', style: TextStyle(fontFamily: t.fontFamily, color: t.textColor, fontSize: 22, fontStyle: t.italic ? FontStyle.italic : FontStyle.normal)),
                                        const SizedBox(height: 6),
                                        Text(t.name, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 10, color: t.textColor.withValues(alpha: 0.85))),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    1 => ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          Row(
                            children: [
                              ElevatedButton.icon(onPressed: _editTextDialog, icon: const Icon(Icons.edit_outlined, size: 16), label: const Text('Edit Text')),
                              const SizedBox(width: 8),
                              IconButton(icon: Icon(Icons.format_bold_rounded, color: _state.bold ? cs.primary : null), onPressed: () => _pushState(_state.copyWith(bold: !_state.bold))),
                              IconButton(icon: Icon(Icons.format_italic_rounded, color: _state.italic ? cs.primary : null), onPressed: () => _pushState(_state.copyWith(italic: !_state.italic))),
                              IconButton(icon: const Icon(Icons.format_align_left_rounded), onPressed: () => _pushState(_state.copyWith(align: TextAlign.left))),
                              IconButton(icon: const Icon(Icons.format_align_center_rounded), onPressed: () => _pushState(_state.copyWith(align: TextAlign.center))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Text('Font: ', style: TextStyle(fontSize: 12)),
                              for (final f in ['serif', 'sans-serif', 'monospace'])
                                Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ChoiceChip(
                                    label: Text(f, style: const TextStyle(fontSize: 11)),
                                    selected: _state.fontFamily == f,
                                    onSelected: (_) => _pushState(_state.copyWith(fontFamily: f)),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                            ],
                          ),
                          Row(
                            children: [
                              const Text('Size', style: TextStyle(fontSize: 12)),
                              Expanded(
                                child: Slider(
                                  min: 14,
                                  max: 38,
                                  value: _state.fontSize,
                                  onChanged: (v) => setState(() => _state = _state.copyWith(fontSize: v)),
                                ),
                              ),
                              Text('${_state.fontSize.round()}', style: const TextStyle(fontSize: 12)),
                            ],
                          ),
                        ],
                      ),
                    2 => ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          const Text('Background Color', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 36,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final c in _swatches)
                                  GestureDetector(
                                    onTap: () => _pushState(_state.copyWith(bgColor: c, clearGradient: true, clearImage: true)),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: cs.outline)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text('Text Color', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 36,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              children: [
                                for (final c in _swatches)
                                  GestureDetector(
                                    onTap: () => _pushState(_state.copyWith(textColor: c)),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      margin: const EdgeInsets.only(right: 8),
                                      decoration: BoxDecoration(color: c, shape: BoxShape.circle, border: Border.all(color: cs.outline)),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          OutlinedButton.icon(
                            onPressed: _pickBackgroundImage,
                            icon: const Icon(Icons.photo_library_outlined, size: 16),
                            label: const Text('Custom Background Photo'),
                          ),
                        ],
                      ),
                    _ => ListView(
                        padding: const EdgeInsets.all(14),
                        children: [
                          Wrap(
                            spacing: 8,
                            children: [
                              for (final preset in [
                                ('Square 1:1', 1.0),
                                ('Portrait 4:5', 0.8),
                                ('Story 9:16', 0.5625),
                                ('Wide 16:9', 1.77),
                              ])
                                ChoiceChip(
                                  label: Text(preset.$1, style: const TextStyle(fontSize: 11.5)),
                                  selected: (_state.aspectRatio - preset.$2).abs() < 0.02,
                                  onSelected: (_) => _pushState(_state.copyWith(aspectRatio: preset.$2, offset: Offset.zero)),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 10,
                            children: [
                              FilterChip(
                                label: const Text('Border'),
                                selected: _state.hasBorder,
                                onSelected: (v) => _pushState(_state.copyWith(hasBorder: v)),
                              ),
                              FilterChip(
                                label: const Text('Quote Marks'),
                                selected: _state.hasQuoteMarks,
                                onSelected: (v) => _pushState(_state.copyWith(hasQuoteMarks: v)),
                              ),
                              FilterChip(
                                label: const Text('Watermark'),
                                selected: _state.showWatermark,
                                onSelected: (v) => _pushState(_state.copyWith(showWatermark: v)),
                              ),
                              ActionChip(
                                label: const Text('Re-center'),
                                onPressed: () => _pushState(_state.copyWith(offset: Offset.zero)),
                              ),
                            ],
                          ),
                        ],
                      ),
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ToolTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ToolTab(this.label, this.icon, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: active ? cs.primary : cs.onSurfaceVariant),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: active ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
