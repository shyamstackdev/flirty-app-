import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/database/app_database.dart';

final dbProvider = Provider<AppDatabase>((ref) => AppDatabase.instance);

/// Incremented whenever favorites, bookmarks, collections, or writings change.
class RefreshNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final dataRefreshProvider = NotifierProvider<RefreshNotifier, int>(RefreshNotifier.new);

/// Theme mode persisted in SharedPreferences.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'flirtly_theme_mode';

  @override
  ThemeMode build() {
    _load();
    return ThemeMode.light;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getString(_key) ?? 'light';
    state = switch (val) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Reading typography preferences (font size + line spacing + serif/sans).
class ReaderSettings {
  final double fontSize;
  final double lineHeight;
  final bool useSerif;

  const ReaderSettings({
    this.fontSize = 18.0,
    this.lineHeight = 1.7,
    this.useSerif = true,
  });

  ReaderSettings copyWith({double? fontSize, double? lineHeight, bool? useSerif}) =>
      ReaderSettings(
        fontSize: fontSize ?? this.fontSize,
        lineHeight: lineHeight ?? this.lineHeight,
        useSerif: useSerif ?? this.useSerif,
      );
}

class ReaderSettingsNotifier extends Notifier<ReaderSettings> {
  @override
  ReaderSettings build() {
    _load();
    return const ReaderSettings();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = ReaderSettings(
      fontSize: prefs.getDouble('reader_font_size') ?? 18.0,
      lineHeight: prefs.getDouble('reader_line_height') ?? 1.7,
      useSerif: prefs.getBool('reader_use_serif') ?? true,
    );
  }

  Future<void> update(ReaderSettings next) async {
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('reader_font_size', next.fontSize);
    await prefs.setDouble('reader_line_height', next.lineHeight);
    await prefs.setBool('reader_use_serif', next.useSerif);
  }
}

final readerSettingsProvider =
    NotifierProvider<ReaderSettingsNotifier, ReaderSettings>(ReaderSettingsNotifier.new);

/// Shared prefill text sent to Quote Studio from any quote/poem/message screen.
class StudioDraftTextNotifier extends Notifier<({String text, String author})?> {
  @override
  ({String text, String author})? build() => null;

  void setContent(String text, String author) {
    state = (text: text, author: author);
  }

  void clear() {
    state = null;
  }
}

final studioPrefillProvider =
    NotifierProvider<StudioDraftTextNotifier, ({String text, String author})?>(
        StudioDraftTextNotifier.new);
