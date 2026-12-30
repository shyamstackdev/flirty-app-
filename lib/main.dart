import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_keys.dart';
import 'app/providers.dart';
import 'app/theme.dart';
import 'domain/models/content_models.dart';
import 'services/notification_service.dart';
import 'ui/screens/discover_screen.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/library_screen.dart';
import 'ui/screens/studio_screen.dart';
import 'ui/screens/write_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  runApp(const ProviderScope(child: FlirtlyApp()));
}

class FlirtlyApp extends ConsumerWidget {
  const FlirtlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Flirtly',
      scaffoldMessengerKey: appScaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      theme: FlirtlyTheme.light(),
      darkTheme: FlirtlyTheme.dark(),
      themeMode: themeMode,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final textScaler = mediaQuery.textScaler.clamp(
          minScaleFactor: 1,
          maxScaleFactor: 1.35,
        );
        return MediaQuery(
          data: mediaQuery.copyWith(textScaler: textScaler),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const FlirtlyStartupGate(),
    );
  }
}

class FlirtlyStartupGate extends StatefulWidget {
  const FlirtlyStartupGate({super.key});

  @override
  State<FlirtlyStartupGate> createState() => _FlirtlyStartupGateState();
}

class _FlirtlyStartupGateState extends State<FlirtlyStartupGate>
    with SingleTickerProviderStateMixin {
  bool _loading = true;
  bool _showOnboarding = false;
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _initialize();
  }

  Future<void> _initialize() async {
    final prefs = await SharedPreferences.getInstance();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _showOnboarding = !(prefs.getBool('onboarding_complete') ?? false);
      _loading = false;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return _InteractiveSplash(controller: _controller);
    if (_showOnboarding) {
      return FlirtlyOnboarding(
        onComplete: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('onboarding_complete', true);
          if (mounted) setState(() => _showOnboarding = false);
        },
      );
    }
    return const FlirtlyShell();
  }
}

class _InteractiveSplash extends StatelessWidget {
  final AnimationController controller;

  const _InteractiveSplash({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: Tween<double>(begin: 0.82, end: 1).animate(
                  CurvedAnimation(parent: controller, curve: Curves.easeInOut),
                ),
                child: Image.asset(
                  'assets/branding/flirtly_welcome.png',
                  width: 300,
                  height: 340,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Getting Flirtly ready...',
                style: FlirtlyTypography.body(color: Colors.white70, size: 15),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: 180,
                child: LinearProgressIndicator(
                  backgroundColor: Colors.white24,
                  color: const Color(0xFFDB174C),
                  minHeight: 4,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FlirtlyOnboarding extends StatefulWidget {
  final VoidCallback onComplete;

  const FlirtlyOnboarding({super.key, required this.onComplete});

  @override
  State<FlirtlyOnboarding> createState() => _FlirtlyOnboardingState();
}

class _FlirtlyOnboardingState extends State<FlirtlyOnboarding> {
  final _pageController = PageController();
  int _page = 0;

  static const _pages = [
    (
      image: 'assets/branding/flirtly_welcome.png',
      title: 'Words for every feeling',
      text: 'Discover romantic quotes, poems, flirty lines, affirmations, and thoughtful messages.',
    ),
    (
      image: 'assets/branding/onboarding_write.jpg',
      title: 'Write in a private space',
      text: 'Create poems, journal entries, letters, and writing prompts that stay on your device.',
    ),
    (
      image: 'assets/branding/onboarding_love.jpg',
      title: 'Share a feeling with someone',
      text: 'Choose a design, add your message, and share a card made with Flirtly.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: widget.onComplete,
                child: const Text('Skip'),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (value) => setState(() => _page = value),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.asset(
                            page.image,
                            width: 280,
                            height: 300,
                            fit: index == 0 ? BoxFit.contain : BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: FlirtlyTypography.display(
                            color: cs.onSurface,
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          page.text,
                          textAlign: TextAlign.center,
                          style: FlirtlyTypography.body(
                            color: cs.onSurfaceVariant,
                            size: 16,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _page == index ? 28 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _page == index ? cs.primary : cs.outline,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    if (_page == _pages.length - 1) {
                      widget.onComplete();
                    } else {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  child: Text(
                    _page == _pages.length - 1 ? 'Start Using Flirtly' : 'Next',
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Primary five-destination shell using IndexedStack to preserve state.
class FlirtlyShell extends StatefulWidget {
  const FlirtlyShell({super.key});

  @override
  State<FlirtlyShell> createState() => _FlirtlyShellState();
}

class _FlirtlyShellState extends State<FlirtlyShell> {
  int _index = 0;
  ContentType _discoverType = ContentType.quote;
  String? _discoverCategory;

  void _setTab(int index) {
    setState(() => _index = index);
  }

  void _openDiscover(ContentType type, {String? category}) {
    setState(() {
      _discoverType = type;
      _discoverCategory = category;
      _index = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          HomeScreen(onNavigateTab: _setTab, onOpenDiscover: _openDiscover),
          DiscoverScreen(
            initialType: _discoverType,
            initialCategory: _discoverCategory,
            onGoToStudio: () => _setTab(4),
          ),
          const WriteScreen(),
          const StudioScreen(),
          const LibraryScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _setTab,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'Discover',
          ),
          NavigationDestination(
            icon: Icon(Icons.edit_note_outlined),
            selectedIcon: Icon(Icons.edit_note_rounded),
            label: 'Create',
          ),
          NavigationDestination(
            icon: Icon(Icons.palette_outlined),
            selectedIcon: Icon(Icons.palette_rounded),
            label: 'Studio',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmarks_outlined),
            selectedIcon: Icon(Icons.bookmarks_rounded),
            label: 'Library',
          ),
        ],
      ),
    );
  }
}
