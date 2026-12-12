import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/auth_controller.dart';
import 'controllers/devotional_audio_controller.dart';
import 'controllers/gita_controller.dart';
import 'core/localization/app_translations.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';

class BhaktiVerseApp extends StatelessWidget {
  final ThemeMode initialThemeMode;
  const BhaktiVerseApp({super.key, this.initialThemeMode = ThemeMode.system});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'BhaktiVerse',
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: AppTranslations.englishLocale,
      fallbackLocale: AppTranslations.englishLocale,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: initialThemeMode,
      initialRoute: AppRoutes.splash,
      getPages: AppRoutes.pages,
      builder: (context, child) {
        return SafeArea(top: false, child: child ?? const SizedBox.shrink());
      },
      initialBinding: BindingsBuilder(() {
        Get.put<AuthController>(AuthController(), permanent: true);
        Get.put<GitaController>(GitaController(), permanent: true);
        Get.put<DevotionalAudioController>(
          DevotionalAudioController(),
          permanent: true,
        );
      }),
    );
  }
}
