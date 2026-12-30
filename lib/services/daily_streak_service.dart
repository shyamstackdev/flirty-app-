import 'package:shared_preferences/shared_preferences.dart';

class DailyStreakUpdate {
  final int streakCount;
  final bool completedToday;
  final bool streakIncreased;
  final bool activityJustCompleted;

  const DailyStreakUpdate({
    required this.streakCount,
    required this.completedToday,
    required this.streakIncreased,
    required this.activityJustCompleted,
  });
}

class DailyStreakService {
  DailyStreakService._();

  static const _streakKey = 'daily_streak_count_v2';
  static const _lastCompletedDayKey = 'daily_streak_last_completed_day_v2';
  static const _readingDayKey = 'daily_streak_reading_day';
  static const _writingDayKey = 'daily_streak_writing_day';

  static String _dayKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static Future<DailyStreakUpdate> _updateStreakIfBothComplete(
    SharedPreferences prefs, {
    required bool activityJustCompleted,
  }) async {
    final today = _dayKey(DateTime.now());
    if (prefs.getString(_readingDayKey) != today ||
        prefs.getString(_writingDayKey) != today) {
      return DailyStreakUpdate(
        streakCount: await currentStreak(),
        completedToday: false,
        streakIncreased: false,
        activityJustCompleted: activityJustCompleted,
      );
    }

    final previous = prefs.getString(_lastCompletedDayKey);
    final streak = prefs.getInt(_streakKey) ?? 0;

    if (previous == today) {
      return DailyStreakUpdate(
        streakCount: streak,
        completedToday: true,
        streakIncreased: false,
        activityJustCompleted: activityJustCompleted,
      );
    }

    final yesterday = _dayKey(DateTime.now().subtract(const Duration(days: 1)));
    final nextStreak = previous == yesterday ? streak + 1 : 1;
    await prefs.setString(_lastCompletedDayKey, today);
    await prefs.setInt(_streakKey, nextStreak);
    return DailyStreakUpdate(
      streakCount: nextStreak,
      completedToday: true,
      streakIncreased: true,
      activityJustCompleted: activityJustCompleted,
    );
  }

  static Future<DailyStreakUpdate> markReadingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dayKey(DateTime.now());
    final activityJustCompleted = prefs.getString(_readingDayKey) != today;
    await prefs.setString(_readingDayKey, today);
    return _updateStreakIfBothComplete(
      prefs,
      activityJustCompleted: activityJustCompleted,
    );
  }

  static Future<DailyStreakUpdate> markWritingComplete() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dayKey(DateTime.now());
    final activityJustCompleted = prefs.getString(_writingDayKey) != today;
    await prefs.setString(_writingDayKey, today);
    return _updateStreakIfBothComplete(
      prefs,
      activityJustCompleted: activityJustCompleted,
    );
  }

  static Future<int> currentStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastCompletedDay = prefs.getString(_lastCompletedDayKey);
    if (lastCompletedDay == null) return 0;

    final today = DateTime.now();
    if (lastCompletedDay != _dayKey(today) &&
        lastCompletedDay != _dayKey(today.subtract(const Duration(days: 1)))) {
      return 0;
    }
    return prefs.getInt(_streakKey) ?? 0;
  }

  static Future<bool> completedReadingToday() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_readingDayKey) == _dayKey(DateTime.now());
  }

  static Future<bool> completedWritingToday() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_writingDayKey) == _dayKey(DateTime.now());
  }
}
