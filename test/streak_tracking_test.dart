import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bhaktiverse/controllers/auth_controller.dart';
import 'package:get/get.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Daily Sadhana Streak Tracking Tests', () {
    late AuthController authController;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      Get.reset();
      authController = Get.put(AuthController());
    });

    tearDown(() {
      Get.reset();
    });

    test('Initial streak is 1 day on first launch', () async {
      await authController.checkAndUpdateDailyStreak();
      expect(authController.streakDays.value, equals(1));
    });

    test('Consecutive day increments streak count', () async {
      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(days: 1));
      final yesterdayStr = '${yesterday.year}-${yesterday.month.toString().padLeft(2, '0')}-${yesterday.day.toString().padLeft(2, '0')}';

      SharedPreferences.setMockInitialValues({
        'last_active_date': yesterdayStr,
        'streak_days': 3,
      });

      await authController.checkAndUpdateDailyStreak();
      expect(authController.streakDays.value, equals(4));
    });

    test('Missed day resets streak count to 1', () async {
      final now = DateTime.now();
      final threeDaysAgo = now.subtract(const Duration(days: 3));
      final oldDateStr = '${threeDaysAgo.year}-${threeDaysAgo.month.toString().padLeft(2, '0')}-${threeDaysAgo.day.toString().padLeft(2, '0')}';

      SharedPreferences.setMockInitialValues({
        'last_active_date': oldDateStr,
        'streak_days': 6,
      });

      await authController.checkAndUpdateDailyStreak();
      expect(authController.streakDays.value, equals(1));
    });

    test('Same day repeated launch keeps the existing streak unchanged', () async {
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      SharedPreferences.setMockInitialValues({
        'last_active_date': todayStr,
        'streak_days': 5,
      });

      await authController.checkAndUpdateDailyStreak();
      expect(authController.streakDays.value, equals(5));
    });
  });
}
