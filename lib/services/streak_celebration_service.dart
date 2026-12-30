import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_keys.dart';
import '../app/theme.dart';

class StreakCelebrationService {
  StreakCelebrationService._();

  static final _player = AudioPlayer();

  static Future<void> celebrate(int streakCount) async {
    HapticFeedback.mediumImpact();

    final messenger = appScaffoldMessengerKey.currentState;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          backgroundColor: FlirtlyColors.deepBurgundy,
          content: Row(
            children: [
              const Icon(
                Icons.celebration_rounded,
                color: FlirtlyColors.softRose,
                size: 30,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'You did it! Reading and writing complete!',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text('$streakCount-day streak! Keep it growing tomorrow.'),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

    try {
      await _player.play(AssetSource('audio/streak_celebration.wav'));
    } on AudioPlayerException catch (error) {
      debugPrint('Could not play the streak celebration chime: $error');
    }
  }

  static void showNextStep(String activity) {
    final messenger = appScaffoldMessengerKey.currentState;
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          content: Text(
            activity == 'reading'
                ? 'Reading done. Write something too to complete today’s streak.'
                : 'Writing done. Finish a reading too to complete today’s streak.',
          ),
        ),
      );
  }
}
