import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ThemeMode initialThemeMode = ThemeMode.system;
  try {
    final prefs = await SharedPreferences.getInstance();
    final savedThemeStr = prefs.getString('app_theme_mode');
    if (savedThemeStr == 'dark') {
      initialThemeMode = ThemeMode.dark;
    } else if (savedThemeStr == 'light') {
      initialThemeMode = ThemeMode.light;
    }
  } catch (_) {}

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }

  runApp(BhaktiVerseApp(initialThemeMode: initialThemeMode));

  // Defer non-critical background services to avoid UI blocking and signal 3 crashes
  Future.delayed(const Duration(seconds: 2), () {
    _initBackgroundServices();
  });
}

void _initBackgroundServices() async {
  try {
    await NotificationService.initialize();
  } catch (e) {
    debugPrint('NotificationService init notice: $e');
  }

  try {
    await MobileAds.instance.initialize();
  } catch (e) {
    debugPrint('MobileAds init notice: $e');
  }
}
