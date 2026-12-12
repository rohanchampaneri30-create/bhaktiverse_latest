import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme.dart';

class NotificationService {
  static const String keyMasterEnabled = 'notif_master_enabled';
  static const String keyMorningEnabled = 'notif_morning_enabled';
  static const String keyGitaEnabled = 'notif_gita_enabled';
  static const String keyEveningEnabled = 'notif_evening_enabled';
  static const String keyStreakEnabled = 'notif_streak_enabled';

  static final RxBool isMasterEnabled = true.obs;
  static final RxBool isMorningEnabled = true.obs;
  static final RxBool isGitaEnabled = true.obs;
  static final RxBool isEveningEnabled = true.obs;
  static final RxBool isStreakEnabled = true.obs;

  static Timer? _reminderTimer;

  static Future<void> initialize() async {
    await loadPreferences();

    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      debugPrint('Notification permission status: ${settings.authorizationStatus}');

      await messaging.getToken().timeout(
        const Duration(seconds: 4),
        onTimeout: () => null,
      );

      // Foreground Message Handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        if (message.notification != null) {
          showDivineInAppBanner(
            title: message.notification?.title ?? 'BhaktiVerse 🪷',
            body: message.notification?.body ?? '',
            payload: message.data['route'],
          );
        }
      });

      // App Opened from Notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        final route = message.data['route']?.toString();
        if (route != null && route.isNotEmpty) {
          Get.toNamed(route);
        }
      });
    } catch (e) {
      debugPrint('Firebase messaging init note: $e');
    }

    startPeriodicScheduleChecker();
  }

  static Future<void> loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      isMasterEnabled.value = prefs.getBool(keyMasterEnabled) ?? true;
      isMorningEnabled.value = prefs.getBool(keyMorningEnabled) ?? true;
      isGitaEnabled.value = prefs.getBool(keyGitaEnabled) ?? true;
      isEveningEnabled.value = prefs.getBool(keyEveningEnabled) ?? true;
      isStreakEnabled.value = prefs.getBool(keyStreakEnabled) ?? true;
    } catch (_) {}
  }

  static Future<void> savePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(keyMasterEnabled, isMasterEnabled.value);
      await prefs.setBool(keyMorningEnabled, isMorningEnabled.value);
      await prefs.setBool(keyGitaEnabled, isGitaEnabled.value);
      await prefs.setBool(keyEveningEnabled, isEveningEnabled.value);
      await prefs.setBool(keyStreakEnabled, isStreakEnabled.value);
    } catch (_) {}
  }

  /// Periodic spiritual schedule checker
  static void startPeriodicScheduleChecker() {
    _reminderTimer?.cancel();
    _reminderTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      checkAndTriggerScheduledReminders();
    });
  }

  static Future<void> checkAndTriggerScheduledReminders() async {
    if (!isMasterEnabled.value) return;

    final now = DateTime.now();
    final hour = now.hour;
    final prefs = await SharedPreferences.getInstance();
    final todayKey = '${now.year}_${now.month}_${now.day}';

    // 1. Morning Japa (6:00 AM - 8:00 AM)
    if (isMorningEnabled.value && hour >= 6 && hour < 8) {
      final sent = prefs.getBool('notif_sent_morning_$todayKey') ?? false;
      if (!sent) {
        await prefs.setBool('notif_sent_morning_$todayKey', true);
        showDivineInAppBanner(
          title: '🌅 બ્રાહ્મ મુહૂર્ત - પ્રાતઃ સાધના (Morning Japa)',
          body: 'ૐ સૂર્યાય નમઃ! આજના મંગલ દિવસની શરૂઆત ૧૦૮ ગાયત્રી મંત્ર અથવા મહામંત્ર જાપથી કરો.',
          payload: '/japa',
        );
      }
    }

    // 2. Mid-day Gita Shloka (12:00 PM - 2:00 PM)
    if (isGitaEnabled.value && hour >= 12 && hour < 14) {
      final sent = prefs.getBool('notif_sent_gita_$todayKey') ?? false;
      if (!sent) {
        await prefs.setBool('notif_sent_gita_$todayKey', true);
        showDivineInAppBanner(
          title: '📖 આજના દિવસનો ગીતા સંદેશ (Daily Shloka)',
          body: 'શ્રીકૃષ્ણ કહે છે: "કર્મણ્યેવાધિકારસ્તે મા ફલેષુ કદાચન..." - આજના દિવસનું માર્ગદર્શન વાંચો.',
          payload: '/gita',
        );
      }
    }

    // 3. Evening Sandhya Aarti (7:00 PM - 9:00 PM)
    if (isEveningEnabled.value && hour >= 19 && hour < 21) {
      final sent = prefs.getBool('notif_sent_evening_$todayKey') ?? false;
      if (!sent) {
        await prefs.setBool('notif_sent_evening_$todayKey', true);
        showDivineInAppBanner(
          title: '🪔 સંધ્યા આરતી & ભજન સ્મરણ (Evening Aarti)',
          body: 'સાંજની સંધ્યા વેળાએ શ્રી હનુમાન ચાલીસા અને મહા આરતી સાંભળી મનને શાંતિ આપો.',
          payload: '/music',
        );
      }
    }

    // 4. Night Sadhana Streak Saver (9:30 PM - 11:30 PM)
    if (isStreakEnabled.value && hour >= 21 && hour < 24) {
      final sent = prefs.getBool('notif_sent_streak_$todayKey') ?? false;
      if (!sent) {
        await prefs.setBool('notif_sent_streak_$todayKey', true);
        showDivineInAppBanner(
          title: '🔥 Sadhana Streak Saver (+200 Karma)',
          body: 'તમારી દૈનિક સાધના સ્ટ્રીક સાચવો! આજના ૨૦૦ બોનસ કર્મા પોઈન્ટ્સ ક્લેઈમ કરવાનું ભૂલશો નહીં.',
          payload: '/profile',
        );
      }
    }
  }

  /// Show rich in-app divine banner with haptic feedback and navigation
  static void showDivineInAppBanner({
    required String title,
    required String body,
    String? payload,
  }) {
    HapticFeedback.mediumImpact();
    SystemSound.play(SystemSoundType.click).catchError((_) {});

    Get.snackbar(
      title,
      body,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 4),
      margin: const EdgeInsets.all(12),
      borderRadius: 18,
      backgroundColor: const Color(0xFF1E1730),
      colorText: Colors.white,
      icon: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppTheme.saffronGradient,
        ),
        child: const Text('🪷', style: TextStyle(fontSize: 16)),
      ),
      mainButton: payload != null
          ? TextButton(
              onPressed: () {
                Get.back();
                Get.toNamed(payload);
              },
              child: const Text(
                'ખોલો 👉',
                style: TextStyle(
                  color: AppTheme.goldAccent,
                  fontWeight: FontWeight.w900,
                ),
              ),
            )
          : null,
      boxShadows: [
        BoxShadow(
          color: AppTheme.saffronPrimary.withValues(alpha: 0.35),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  /// Trigger instant test notifications for user verification
  static void triggerTestNotification(String type) {
    switch (type) {
      case 'morning':
        showDivineInAppBanner(
          title: '🌅 પ્રાતઃ સાધના રીમાઇન્ડર (06:00 AM)',
          body: 'ૐ સૂર્યાય નમઃ! આજના મંગલ દિવસની શરૂઆત ૧૦૮ ગાયત્રી મંત્ર અથવા મહામંત્ર જાપથી કરો.',
          payload: '/japa',
        );
        break;
      case 'gita':
        showDivineInAppBanner(
          title: '📖 આજના દિવસનો ગીતા શ્લોક (12:30 PM)',
          body: 'શ્રીકૃષ્ણ કહે છે: "કર્મણ્યેવાધિકારસ્તે મા ફલેષુ કદાચન..." - આજના દિવસનું માર્ગદર્શન વાંચો.',
          payload: '/gita',
        );
        break;
      case 'evening':
        showDivineInAppBanner(
          title: '🪔 સંધ્યા આરતી & ભજન સ્મરણ (07:00 PM)',
          body: 'સાંજની સંધ્યા વેળાએ શ્રી હનુમાન ચાલીસા અને મહા આરતી સાંભળી મનને શાંતિ આપો.',
          payload: '/music',
        );
        break;
      case 'streak':
        showDivineInAppBanner(
          title: '🔥 Sadhana Streak Saver (09:30 PM)',
          body: 'તમારી દૈનિક સાધના સ્ટ્રીક સાચવો! આજના ૨૦૦ બોનસ કર્મા પોઈન્ટ્સ ક્લેઈમ કરો.',
          payload: '/profile',
        );
        break;
      default:
        showDivineInAppBanner(
          title: '🔔 BhaktiVerse દિવ્ય સંદેશ',
          body: 'તમારા સાધના નોટિફિકેશન્સ સક્રિય છે. હરિ ૐ તત્સત્!',
        );
    }
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase background message handler
}
