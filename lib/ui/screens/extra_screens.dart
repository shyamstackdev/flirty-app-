import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models/content_models.dart';
import '../../services/notification_service.dart';
import '../widgets/editorial_widgets.dart';
import 'detail_screens.dart';

/// Quote Calendar — revisit daily quotes from previous days.
class QuoteCalendarScreen extends ConsumerStatefulWidget {
  const QuoteCalendarScreen({super.key});

  @override
  ConsumerState<QuoteCalendarScreen> createState() => _QuoteCalendarScreenState();
}

class _QuoteCalendarScreenState extends ConsumerState<QuoteCalendarScreen> {
  DateTime _selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;
    final days = List.generate(14, (i) => DateTime.now().subtract(Duration(days: i)));

    return Scaffold(
      appBar: AppBar(title: const Text('Quote Calendar')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          SizedBox(
            height: 76,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: days.length,
              itemBuilder: (context, i) {
                final d = days[i];
                final active = d.year == _selected.year && d.month == _selected.month && d.day == _selected.day;
                return GestureDetector(
                  onTap: () => setState(() => _selected = d),
                  child: Container(
                    width: 58,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: active ? cs.primary : cs.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: active ? cs.primary : cs.outline),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(DateFormat('E').format(d).toUpperCase(), style: TextStyle(fontSize: 10, color: active ? Colors.white70 : cs.onSurfaceVariant)),
                        const SizedBox(height: 4),
                        Text('${d.day}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: active ? Colors.white : cs.onSurface)),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          FutureBuilder<ContentItem?>(
            future: db.getDailyItem(ContentType.quote, forDate: _selected),
            builder: (context, snap) {
              final q = snap.data;
              if (q == null) return const SizedBox.shrink();
              return ContentItemTile(
                item: q,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ContentDetailScreen(item: q)),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Mood Discovery
class MoodDiscoveryScreen extends ConsumerStatefulWidget {
  const MoodDiscoveryScreen({super.key});

  @override
  ConsumerState<MoodDiscoveryScreen> createState() => _MoodDiscoveryScreenState();
}

class _MoodDiscoveryScreenState extends ConsumerState<MoodDiscoveryScreen> {
  String _mood = 'Romantic';
  static const _moods = ['Romantic', 'Warm', 'Playful', 'Calm', 'Reflective', 'Melancholic', 'Wise', 'Uplifting', 'Tender'];

  @override
  Widget build(BuildContext context) {
    final db = ref.read(dbProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Discover by Mood')),
      body: Column(
        children: [
          SizedBox(
            height: 54,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: _moods
                  .map((m) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(m),
                          selected: _mood == m,
                          onSelected: (_) => setState(() => _mood = m),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<ContentItem>>(
              future: db.getItems(mood: _mood, limit: 80),
              builder: (context, snap) {
                final items = snap.data ?? const [];
                if (items.isEmpty) {
                  return const EmptyEditorialState(
                    icon: Icons.mood_outlined,
                    title: 'No items for this mood',
                    message: 'Choose another mood above to explore.',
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
          ),
        ],
      ),
    );
  }
}

/// Reading Journey & Offline Library Overview
class ReadingJourneyScreen extends ConsumerWidget {
  const ReadingJourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Reading Journey')),
      body: FutureBuilder(
        future: Future.wait([
          db.getCatalogCounts(),
          db.getFavorites(),
          db.getRecentlyViewed(limit: 100),
          db.getWritingDocs(),
          db.getJournalEntries(),
          db.getLetters(),
        ]),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final counts = snap.data![0] as Map<String, int>;
          final favs = (snap.data![1] as List).length;
          final read = (snap.data![2] as List).length;
          final docs = (snap.data![3] as List).length;
          final journals = (snap.data![4] as List).length;
          final letters = (snap.data![5] as List).length;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const EditorialSectionHeader(title: 'Your Personal Activity'),
              const SizedBox(height: 10),
              _StatRow('Favorites Saved', '$favs', cs),
              _StatRow('Works Read', '$read', cs),
              _StatRow('Writing Drafts', '$docs', cs),
              _StatRow('Journal Entries', '$journals', cs),
              _StatRow('Letters & Capsules', '$letters', cs),
              const SizedBox(height: 24),
              const EditorialSectionHeader(title: 'Offline Verified Catalog'),
              const SizedBox(height: 10),
              _StatRow('Quotes', '${counts['quote'] ?? 0}', cs),
              _StatRow('Complete Public-Domain Poems', '${counts['poem'] ?? 0}', cs),
              _StatRow('Original Flirty Lines', '${counts['flirt_line'] ?? 0}', cs),
              _StatRow('Romantic Messages', '${counts['romantic_message'] ?? 0}', cs),
              _StatRow('Writing Prompts', '${counts['prompt'] ?? 0}', cs),
              _StatRow('Daily Affirmations', '${counts['affirmation'] ?? 0}', cs),
            ],
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  final ColorScheme cs;
  const _StatRow(this.label, this.value, this.cs);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cs.outline),
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: FlirtlyTypography.body(color: cs.onSurface))),
          Text(value, style: FlirtlyTypography.section(color: cs.primary, size: 17)),
        ],
      ),
    );
  }
}

/// Settings, Notifications, Privacy & Content Rights Register
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _dailyQuote = false;
  bool _dailyPoetry = false;
  bool _dailyPrompt = false;
  bool _dailyAffirm = false;
  bool _pinLock = false;
  TimeOfDay _notifyTime = const TimeOfDay(hour: 8, minute: 30);

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _dailyQuote = prefs.getBool('notify_quote') ?? false;
      _dailyPoetry = prefs.getBool('notify_poetry') ?? false;
      _dailyPrompt = prefs.getBool('notify_prompt') ?? false;
      _dailyAffirm = prefs.getBool('notify_affirm') ?? false;
      _pinLock = (prefs.getString('journal_pin') ?? '').isNotEmpty;
      _notifyTime = TimeOfDay(
        hour: prefs.getInt('notify_hour') ?? 8,
        minute: prefs.getInt('notify_minute') ?? 30,
      );
    });
  }

  Future<void> _toggleNotification(String key, int id, String title, String body, bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    if (enable) {
      final ok = await NotificationService.instance.requestPermission();
      if (!ok && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Notification permission denied in system settings.')),
        );
        return;
      }
      await NotificationService.instance.scheduleDaily(
        id: id,
        title: title,
        body: body,
        hour: _notifyTime.hour,
        minute: _notifyTime.minute,
      );
    } else {
      await NotificationService.instance.cancel(id);
    }
    await prefs.setBool(key, enable);
    await _loadPrefs();
  }

  Future<void> _setJournalPin(bool enable) async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    if (!enable) {
      await prefs.remove('journal_pin');
      setState(() => _pinLock = false);
      return;
    }

    final firstController = TextEditingController();
    final confirmController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Create Journal PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: firstController,
              autofocus: true,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                labelText: 'New 4-digit PIN',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 4,
              textAlign: TextAlign.center,
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final first = firstController.text;
              final valid = first.length == 4 &&
                  RegExp(r'^\d{4}$').hasMatch(first) &&
                  first == confirmController.text;
              Navigator.pop(ctx, valid);
            },
            child: const Text('Save PIN'),
          ),
        ],
      ),
    );
    if (result == true) {
      await prefs.setString('journal_pin', firstController.text);
      setState(() => _pinLock = true);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Journal PIN saved')),
        );
      }
    } else if (mounted && enable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter matching 4-digit PINs')),
      );
    }
    firstController.dispose();
    confirmController.dispose();
  }

  Future<void> _openStore(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Play')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Privacy')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('APPEARANCE', style: FlirtlyTypography.overline(color: cs.primary)),
          const SizedBox(height: 8),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined, size: 16)),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined, size: 16)),
              ButtonSegment(value: ThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_outlined, size: 16)),
            ],
            selected: {themeMode},
            onSelectionChanged: (s) => ref.read(themeModeProvider.notifier).setMode(s.first),
          ),
          const SizedBox(height: 24),

          Text('NOTIFICATIONS', style: FlirtlyTypography.overline(color: cs.primary)),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Preferred Time'),
            subtitle: Text(_notifyTime.format(context)),
            trailing: const Icon(Icons.schedule_outlined),
            onTap: () async {
              final picked = await showTimePicker(context: context, initialTime: _notifyTime);
              if (picked != null) {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('notify_hour', picked.hour);
                await prefs.setInt('notify_minute', picked.minute);
                setState(() => _notifyTime = picked);
              }
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Daily Quote'),
            value: _dailyQuote,
            onChanged: (v) => _toggleNotification(
              'notify_quote',
              NotificationService.dailyQuoteId,
              'Flirtly · Quote of the Day',
              'A thoughtful line is waiting for you.',
              v,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Daily Poetry'),
            value: _dailyPoetry,
            onChanged: (v) => _toggleNotification(
              'notify_poetry',
              NotificationService.dailyPoetryId,
              'Flirtly · Daily Poem',
              'Take two quiet minutes with a classic poem.',
              v,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Writing Prompt'),
            value: _dailyPrompt,
            onChanged: (v) => _toggleNotification(
              'notify_prompt',
              NotificationService.dailyPromptId,
              'Flirtly · Writing Prompt',
              'Capture a thought in your private studio.',
              v,
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Daily Affirmation'),
            value: _dailyAffirm,
            onChanged: (v) => _toggleNotification(
              'notify_affirm',
              NotificationService.dailyAffirmationId,
              'Flirtly · Daily Affirmation',
              'A gentle reminder for your day.',
              v,
            ),
          ),
          const Divider(height: 32),

          Text('PRIVACY & SECURITY', style: FlirtlyTypography.overline(color: cs.primary)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('PIN Lock for Journal'),
            subtitle: Text(_pinLock
                ? 'Private journal entries require a 4-digit PIN'
                : 'Add a 4-digit PIN to protect private entries'),
            value: _pinLock,
            onChanged: _setJournalPin,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.verified_user_outlined),
            title: const Text('Sources & Licensing Register'),
            subtitle: const Text('Public-domain citations and copyright policy'),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const SourcesLicenseScreen()),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.delete_forever_outlined, color: FlirtlyColors.danger),
            title: const Text('Delete All Private Writing', style: TextStyle(color: FlirtlyColors.danger)),
            subtitle: const Text('Clears drafts, journal entries, letters, and designs'),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete All Private Writing?'),
                  content: const Text('This permanently removes all drafts, journal entries, letters, and Quote Studio projects on this device.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: FlirtlyColors.danger),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete Everything'),
                    ),
                  ],
                ),
              );
              if (ok == true) {
                await ref.read(dbProvider).deleteAllPrivateWriting();
                ref.read(dataRefreshProvider.notifier).bump();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('All private writing removed')),
                  );
                }
              }
            },
          ),
          const Divider(height: 32),
          Text('ABOUT FLIRTLY', style: FlirtlyTypography.overline(color: cs.onSurfaceVariant)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cs.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Find Your Vibe',
                  style: FlirtlyTypography.section(color: cs.primary, size: 19),
                ),
                const SizedBox(height: 8),
                Text(
                  'Flirtly is an offline-first space for words, feelings, poetry, romantic messages, affirmations, and personal writing. Explore curated content, save favorites, create private journals and letters, and turn meaningful words into shareable Quote Studio designs.',
                  style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 13.5),
                ),
                const SizedBox(height: 12),
                Text(
                  'Completely free · No ads · No subscriptions · No account required · Private on this device',
                  style: FlirtlyTypography.label(color: cs.onSurface, size: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('TRY OUR OTHER APPS', style: FlirtlyTypography.overline(color: cs.primary)),
          const SizedBox(height: 10),
          _OtherAppCard(
            logoAsset: 'assets/branding/growlly.png',
            name: 'Growlly',
            description:
                'Share your progress and stay consistent with habit tracking, tasks, goals, a Pomodoro timer, journal, achievements, and progress monitoring.',
            onTap: () => _openStore(
              'https://play.google.com/store/apps/details?id=growly.ghanashyam.myapp',
            ),
          ),
          _OtherAppCard(
            logoAsset: 'assets/branding/byapari_os.png',
            name: 'Byapari OS',
            description:
                'Manage digital Khata, sales, purchases, billing, invoices, inventory, customers, suppliers, expenses, and business reports.',
            onTap: () => _openStore(
              'https://play.google.com/store/apps/details?id=byaparios.gorkhabyte.myapp',
            ),
          ),
          _OtherAppCard(
            logoAsset: 'assets/branding/recipe_mix.png',
            name: 'Recipe Mix AI Chef Pro',
            description:
                'Discover recipes, plan weekly meals, manage pantry items and shopping lists, and get AI cooking help with step-by-step guidance.',
            onTap: () => _openStore(
              'https://play.google.com/store/apps/details?id=com.ghanashyam.receipemix',
            ),
          ),
          _OtherAppCard(
            logoAsset: 'assets/branding/guff_sansar.png',
            name: 'Guff Sansar',
            description:
                'Express yourself anonymously through confessions, stories, communities, a private journal, and an AI companion.',
            onTap: () => _openStore(
              'https://play.google.com/store/apps/details?id=com.gorkhabyte.guffsansar',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Flirtly v1.0.0 · Completely free · Zero ads · Zero subscriptions · Offline-first · Guest-first (no registration required).',
            style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 12.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Proudly open source · App code licensed under MIT',
            style: FlirtlyTypography.label(color: cs.primary, size: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'The public source repository link will be added when available. Bundled content and media keep their own licenses.',
            style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 12),
          ),
        ],
      ),
    );
  }
}

class _OtherAppCard extends StatelessWidget {
  final String logoAsset;
  final String name;
  final String description;
  final VoidCallback onTap;

  const _OtherAppCard({
    required this.logoAsset,
    required this.name,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 96),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outline),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: cs.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      logoAsset,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: FlirtlyTypography.section(
                          color: cs.onSurface,
                          size: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        style: FlirtlyTypography.body(
                          color: cs.onSurfaceVariant,
                          size: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.open_in_new_rounded,
                  color: cs.primary,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SourcesLicenseScreen extends ConsumerWidget {
  const SourcesLicenseScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.read(dbProvider);
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Sources & Licensing')),
      body: FutureBuilder<List<ContentSourceRecord>>(
        future: db.getSources(),
        builder: (context, snap) {
          final sources = snap.data ?? const [];
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sources.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final s = sources[i];
              final isRestricted = s.termsStatus.contains('restricted');
              return Container(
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
                        Expanded(child: Text(s.name, style: FlirtlyTypography.section(size: 16))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isRestricted ? cs.error.withValues(alpha: 0.12) : FlirtlyColors.success.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            isRestricted ? 'NO SCRAPING' : 'VERIFIED',
                            style: FlirtlyTypography.overline(color: isRestricted ? cs.error : FlirtlyColors.success),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(s.license, style: FlirtlyTypography.label(color: cs.primary, size: 11.5)),
                    const SizedBox(height: 6),
                    Text(s.notes, style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 12.5)),
                    const SizedBox(height: 4),
                    Text('${s.url} · Checked ${s.verifiedAt}', style: FlirtlyTypography.body(color: cs.onSurfaceVariant, size: 11)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
