import 'package:flirtly/services/daily_streak_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'streak counts only after reading and writing are both complete',
    () async {
      final reading = await DailyStreakService.markReadingComplete();
      expect(reading.streakCount, 0);
      expect(reading.completedToday, isFalse);
      expect(reading.streakIncreased, isFalse);
      expect(reading.activityJustCompleted, isTrue);
      expect(await DailyStreakService.currentStreak(), 0);
      expect(await DailyStreakService.completedReadingToday(), isTrue);
      expect(await DailyStreakService.completedWritingToday(), isFalse);

      final writing = await DailyStreakService.markWritingComplete();
      expect(writing.streakCount, 1);
      expect(writing.completedToday, isTrue);
      expect(writing.streakIncreased, isTrue);
      expect(writing.activityJustCompleted, isTrue);

      final repeated = await DailyStreakService.markReadingComplete();
      expect(repeated.streakCount, 1);
      expect(repeated.streakIncreased, isFalse);
      expect(repeated.activityJustCompleted, isFalse);

      expect(await DailyStreakService.currentStreak(), 1);
      expect(await DailyStreakService.completedReadingToday(), isTrue);
      expect(await DailyStreakService.completedWritingToday(), isTrue);
    },
  );
}
