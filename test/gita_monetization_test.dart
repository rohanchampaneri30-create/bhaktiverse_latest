import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhaktiverse/controllers/gita_controller.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Gita 24-Hour Monetization & Shloka Access Tests', () {
    late GitaController controller;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      controller = Get.put(GitaController());
    });

    tearDown(() {
      Get.reset();
    });

    test('First 2 Shlokas are always free without unlocking', () {
      for (int v = 1; v <= 2; v++) {
        expect(controller.isVerseAccessible(1, v), isTrue);
        expect(controller.isVerseAccessible(2, v), isTrue);
      }
    });

    test('Shloka 3 onwards is locked by default', () {
      expect(controller.isVerseAccessible(1, 3), isFalse);
      expect(controller.isVerseAccessible(1, 47), isFalse);
      expect(controller.isVerseAccessible(2, 3), isFalse);
    });

    test('5-Shloka batch unlock opens exactly 5 verses per unlock', () async {
      // Initially: Verses 1 and 2 are free, 3 is locked
      expect(controller.isVerseAccessible(1, 1), isTrue);
      expect(controller.isVerseAccessible(1, 2), isTrue);
      expect(controller.isVerseAccessible(1, 3), isFalse);

      // Unlock 1st batch (Verses 3 to 7)
      final newLimit1 = await controller.unlockNextVersesBatch(1, batchSize: 5);
      expect(newLimit1, equals(7));
      expect(controller.isVerseAccessible(1, 3), isTrue);
      expect(controller.isVerseAccessible(1, 7), isTrue);
      expect(
        controller.isVerseAccessible(1, 8),
        isFalse,
      ); // Verse 8 still locked

      // Unlock 2nd batch (Verses 8 to 12)
      final newLimit2 = await controller.unlockNextVersesBatch(1, batchSize: 5);
      expect(newLimit2, equals(12));
      expect(controller.isVerseAccessible(1, 8), isTrue);
      expect(controller.isVerseAccessible(1, 12), isTrue);
      expect(
        controller.isVerseAccessible(1, 13),
        isFalse,
      ); // Verse 13 still locked

      // Chapter 2 remains at default (Verses 1-2 free, 3 locked)
      expect(controller.isVerseAccessible(2, 2), isTrue);
      expect(controller.isVerseAccessible(2, 3), isFalse);
    });

    test('Watching 24-hour pass unlocks entire chapter', () async {
      // Unlock Chapter 1 fully for 24 hours
      await controller.unlockChapterFor24Hours(1);

      // Verify Chapter 1 Shloka 3 and higher are accessible
      expect(controller.isChapterUnlocked(1), isTrue);
      expect(controller.isVerseAccessible(1, 3), isTrue);
      expect(controller.isVerseAccessible(1, 47), isTrue);

      // Chapter 2 Shloka 3 should still be locked
      expect(controller.isChapterUnlocked(2), isFalse);
      expect(controller.isVerseAccessible(2, 3), isFalse);
    });

    test('Remaining unlock time format check', () async {
      await controller.unlockChapterFor24Hours(1);
      final remaining = controller.getRemainingUnlockTime(1);
      expect(remaining.contains('કલાક'), isTrue);
    });

    test(
      'All 18 Adhyayas have exact authentic verse counts (Total 700 Shlokas)',
      () {
        final expectedVerseCounts = {
          1: 47,
          2: 72,
          3: 43,
          4: 42,
          5: 29,
          6: 47,
          7: 30,
          8: 28,
          9: 34,
          10: 42,
          11: 55,
          12: 20,
          13: 34,
          14: 27,
          15: 20,
          16: 24,
          17: 28,
          18: 78,
        };

        int totalSum = 0;
        for (int ch = 1; ch <= 18; ch++) {
          final expectedCount = expectedVerseCounts[ch]!;
          totalSum += expectedCount;
          final verses = controller.getVersesForChapter(ch);
          expect(
            verses.length,
            equals(expectedCount),
            reason: 'Chapter $ch must have exactly $expectedCount verses',
          );
          expect(verses.first['verseNo'], equals(1));
          expect(verses.last['verseNo'], equals(expectedCount));
          expect(verses.first['sanskrit'], isNotEmpty);
          expect(verses.first['gujarati'], isNotEmpty);
        }
        expect(totalSum, equals(700));
      },
    );

    test('Audio recitation stops and is prevented on locked verses', () async {
      // Verse 1 and 2 can start audio
      await controller.startAudioFromVerse(1, 1);
      // Wait for async handler
      expect(controller.isVerseAccessible(1, 1), isTrue);

      // Attempting to play locked Verse 3 directly must be prevented
      await controller.startAudioFromVerse(1, 3);
      expect(controller.isPlaying.value, isFalse);
      expect(controller.ttsStatus.value, equals('locked'));

      // After unlocking, audio can play
      await controller.unlockChapterFor24Hours(1);
      await controller.startAudioFromVerse(1, 3);
      expect(controller.isPlaying.value, isTrue);
    });
  });
}
