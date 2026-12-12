import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhaktiverse/controllers/auth_controller.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Karma Economy, Sadhak Ranks & Store Tests', () {
    late AuthController auth;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'karma_points': 400});
      Get.reset();
      auth = Get.put(AuthController());
      await Future.delayed(const Duration(milliseconds: 50));
    });

    tearDown(() {
      Get.reset();
    });

    test('Sadhak Ranks dynamically update based on Karma Points', () async {
      // 400 Points -> Seeker
      auth.karmaPoints.value = 400;
      expect(auth.sadhakTitle.contains('Seeker'), isTrue);
      expect(auth.sadhakBadgeIcon, '🥉');
      expect(auth.nextLevelTarget, 500);

      // 750 Points -> Devotee
      auth.karmaPoints.value = 750;
      expect(auth.sadhakTitle.contains('Devotee'), isTrue);
      expect(auth.sadhakBadgeIcon, '🥈');
      expect(auth.nextLevelTarget, 1500);

      // 1800 Points -> Dharma Guardian
      auth.karmaPoints.value = 1800;
      expect(auth.sadhakTitle.contains('Dharma'), isTrue);
      expect(auth.sadhakBadgeIcon, '🥇');
      expect(auth.nextLevelTarget, 3000);

      // 3500 Points -> Gita Scholar
      auth.karmaPoints.value = 3500;
      expect(auth.sadhakTitle.contains('Scholar'), isTrue);
      expect(auth.sadhakBadgeIcon, '📜');
      expect(auth.nextLevelTarget, 5000);

      // 5500 Points -> Supreme Yogi
      auth.karmaPoints.value = 5500;
      expect(auth.sadhakTitle.contains('Yogi'), isTrue);
      expect(auth.sadhakBadgeIcon, '👑');
    });

    test('Karma points spending and validation', () async {
      auth.karmaPoints.value = 300;

      // Spends 200 Karma successfully
      final success = await auth.spendKarma(200, reason: 'Gita Unlock');
      expect(success, isTrue);
      expect(auth.karmaPoints.value, 100);

      // Fails to spend 200 with only 100 left
      final fail = await auth.spendKarma(200, reason: 'Gita Unlock 2');
      expect(fail, isFalse);
      expect(auth.karmaPoints.value, 100);
    });

    test('Wallpaper unlock via Karma', () async {
      auth.karmaPoints.value = 250;

      final unlocked = await auth.unlockWallpaper('krishna_vrindavan', 100);
      expect(unlocked, isTrue);
      expect(auth.isWallpaperUnlocked('krishna_vrindavan'), isTrue);
      expect(auth.karmaPoints.value, 150);
    });
  });
}
