import 'package:flutter_test/flutter_test.dart';
import 'package:bhaktiverse/core/localization/app_translations.dart';
import 'package:bhaktiverse/routes/app_routes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('BhaktiVerse Production Readiness & Sanity Tests', () {
    test('Translations contains Gujarati, Hindi, and English keys', () {
      final translations = AppTranslations();
      final keys = translations.keys;

      expect(keys.containsKey('gu_IN'), isTrue);
      expect(keys.containsKey('hi_IN'), isTrue);
      expect(keys.containsKey('en_US'), isTrue);

      final gu = keys['gu_IN']!;
      final hi = keys['hi_IN']!;
      final en = keys['en_US']!;

      expect(gu['app_name'], equals('BhaktiVerse'));
      expect(hi['app_name'], equals('BhaktiVerse'));
      expect(en['app_name'], equals('BhaktiVerse'));

      // Verify essential navigation keys
      expect(gu['nav_home'], isNotEmpty);
      expect(hi['nav_home'], isNotEmpty);
      expect(en['nav_home'], isNotEmpty);

      expect(gu['nav_gita'], isNotEmpty);
      expect(hi['nav_gita'], isNotEmpty);
      expect(en['nav_gita'], isNotEmpty);
    });

    test('All App Routes and Pages are properly declared', () {
      expect(AppRoutes.pages, isNotEmpty);
      final pageNames = AppRoutes.pages.map((p) => p.name).toSet();

      expect(pageNames.contains(AppRoutes.splash), isTrue);
      expect(pageNames.contains(AppRoutes.login), isTrue);
      expect(pageNames.contains(AppRoutes.register), isTrue);
      expect(pageNames.contains(AppRoutes.forgotPassword), isTrue);
      expect(pageNames.contains(AppRoutes.home), isTrue);
      expect(pageNames.contains(AppRoutes.gita), isTrue);
      expect(pageNames.contains(AppRoutes.japa), isTrue);
      expect(pageNames.contains(AppRoutes.music), isTrue);
      expect(pageNames.contains(AppRoutes.meditation), isTrue);
      expect(pageNames.contains(AppRoutes.quiz), isTrue);
      expect(pageNames.contains(AppRoutes.profile), isTrue);
    });
  });
}
