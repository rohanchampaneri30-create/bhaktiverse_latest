import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/localization/app_translations.dart';
import '../routes/app_routes.dart';
import 'gita_controller.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.isRegistered<AuthController>() ? Get.find<AuthController>() : Get.put(AuthController(), permanent: true);

  FirebaseAuth get _auth => FirebaseAuth.instance;
  FirebaseFirestore get _db => FirebaseFirestore.instance;

  final Rxn<User> firebaseUser = Rxn<User>();
  final RxBool isLoggedIn = false.obs;
  final RxBool isGuest = false.obs;
  final RxBool isLoading = false.obs;

  // Profile Observables
  final RxString displayName = 'Devotee Ananda 🙏'.obs;
  final RxString email = 'devotee@bhaktiverse.com'.obs;
  final RxString preferredLanguage = 'English'.obs;
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxInt karmaPoints = 50.obs;
  final RxInt spiritualLevel = 1.obs;
  final RxInt streakDays = 1.obs;
  final RxInt totalChants = 0.obs;
  final RxInt totalVersesRead = 0.obs;
  final RxInt totalMeditationMinutes = 0.obs;
  final RxSet<String> readVerseKeys = <String>{}.obs;
  final RxBool isDailyBlessingClaimedToday = false.obs;

  StreamSubscription<User?>? _authSubscription;

  @override
  void onInit() {
    super.onInit();
    _loadLocalProfile();
    _initAuthListener();
  }

  @override
  void onClose() {
    _authSubscription?.cancel();
    super.onClose();
  }

  Future<void> _loadLocalProfile() async {
    try {
      User? currentUser;
      try {
        currentUser = _auth.currentUser;
      } catch (_) {}

      final prefs = await SharedPreferences.getInstance();
      final isLocallyLoggedIn = prefs.getBool('is_logged_in') ?? false;
      final savedEmail = prefs.getString('user_email');
      isGuest.value = prefs.getBool('is_guest_user') ?? false;

      if (currentUser != null) {
        isLoggedIn.value = true;
        isGuest.value = false;
        displayName.value = currentUser.displayName ?? currentUser.email?.split('@')[0] ?? 'Devotee';
        email.value = currentUser.email ?? '';
        await prefs.setBool('is_logged_in', true);
        await prefs.setBool('is_guest_user', false);
        if (currentUser.email != null) {
          await prefs.setString('user_email', currentUser.email!);
        }
        _fetchUserProfileFromFirestore(currentUser.uid);
      } else if (isLocallyLoggedIn || (savedEmail != null && savedEmail.isNotEmpty)) {
        isLoggedIn.value = true;
        isGuest.value = false;
      }

      final savedName = prefs.getString('user_display_name');
      if (savedName != null && savedName.isNotEmpty) {
        displayName.value = savedName;
      }
      if (savedEmail != null && savedEmail.isNotEmpty) {
        email.value = savedEmail;
      }
      final savedLang = prefs.getString('user_pref_lang');
      if (savedLang != null && savedLang.isNotEmpty) {
        preferredLanguage.value = savedLang;
        _syncToGitaController(savedLang);
      }
      final locale = await AppTranslations.getSavedLocale();
      if (Get.context != null && Get.locale?.languageCode != locale.languageCode) {
        Get.updateLocale(locale);
      }
      final savedTheme = prefs.getString('app_theme_mode');
      if (savedTheme == 'dark') {
        themeMode.value = ThemeMode.dark;
        Get.changeThemeMode(ThemeMode.dark);
      } else if (savedTheme == 'light') {
        themeMode.value = ThemeMode.light;
        Get.changeThemeMode(ThemeMode.light);
      } else if (savedTheme == 'system') {
        themeMode.value = ThemeMode.system;
        Get.changeThemeMode(ThemeMode.system);
      }

      karmaPoints.value = prefs.getInt('karma_points') ?? 50;
      totalChants.value = prefs.getInt('total_chants') ?? 0;
      totalMeditationMinutes.value = prefs.getInt('total_meditation_minutes') ?? 0;
      final savedReadVerses = prefs.getStringList('read_verse_keys');
      if (savedReadVerses != null) {
        readVerseKeys.assignAll(savedReadVerses);
      }
      totalVersesRead.value = prefs.getInt('total_verses_read') ?? readVerseKeys.length;
      final savedWallpapers = prefs.getStringList('unlocked_wallpapers');
      if (savedWallpapers != null) {
        unlockedWallpapers.addAll(savedWallpapers);
      }
      await checkAndUpdateDailyStreak();
    } catch (_) {}
  }

  Future<void> checkAndUpdateDailyStreak() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      final lastActiveDate = prefs.getString('last_active_date');
      int currentStreak = prefs.getInt('streak_days') ?? 1;

      if (lastActiveDate == null) {
        // First ever app launch
        currentStreak = 1;
        await prefs.setString('last_active_date', todayStr);
        await prefs.setInt('streak_days', currentStreak);
      } else if (lastActiveDate != todayStr) {
        final lastDateParts = lastActiveDate.split('-').map(int.parse).toList();
        final lastDateTime = DateTime(lastDateParts[0], lastDateParts[1], lastDateParts[2]);
        final differenceInDays = DateTime(now.year, now.month, now.day).difference(lastDateTime).inDays;

        if (differenceInDays == 1) {
          // Consecutive Day! Increase streak!
          currentStreak += 1;
          // Award milestone bonus karma
          if (currentStreak % 7 == 0) {
            await addKarma(50, reason: '$currentStreak Days Sadhana Streak Bonus 🔥');
          }
        } else if (differenceInDays > 1) {
          // Missed 1 or more days -> Reset streak to 1
          currentStreak = 1;
        }

        await prefs.setString('last_active_date', todayStr);
        await prefs.setInt('streak_days', currentStreak);
      }

      streakDays.value = currentStreak;

      // Check if Daily Karma Blessing was claimed today
      final lastClaimedBlessing = prefs.getString('daily_karma_last_claimed_date');
      isDailyBlessingClaimedToday.value = (lastClaimedBlessing == todayStr);

      // Sync to Firestore if user is authenticated
      final uid = _auth.currentUser?.uid;
      if (uid != null) {
        await _db.collection('users').doc(uid).set({
          'streakDays': currentStreak,
          'lastActiveDate': todayStr,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Streak calculation notice: $e');
    }
  }

  /// Claims the daily rewarded karma blessing (50 points) once per day.
  /// Hides the card for the rest of the day and unlocks next day.
  Future<bool> claimDailyKarmaBlessing() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      final todayStr = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final lastClaimedDate = prefs.getString('daily_karma_last_claimed_date');
      if (lastClaimedDate == todayStr) {
        isDailyBlessingClaimedToday.value = true;
        return false;
      }

      // Exactly 50 points awarded per user request
      await addKarma(50, reason: 'Daily Karma Blessing 🎁 (+50)');
      await prefs.setString('daily_karma_last_claimed_date', todayStr);
      isDailyBlessingClaimedToday.value = true;
      return true;
    } catch (e) {
      debugPrint('Daily blessing claim notice: $e');
      // Fallback add 50 points directly
      karmaPoints.value += 50;
      isDailyBlessingClaimedToday.value = true;
      return true;
    }
  }

  Future<void> updateThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_theme_mode', mode.name);
    } catch (_) {}
  }

  void _syncToGitaController(String lang) {
    try {
      if (Get.isRegistered<GitaController>()) {
        GitaController.to.syncLanguageFromUserPreference(lang);
      }
    } catch (_) {}
  }

  void _initAuthListener() {
    try {
      _authSubscription = _auth.authStateChanges().listen((User? user) async {
        firebaseUser.value = user;
        if (user != null) {
          isLoggedIn.value = true;
          isGuest.value = false;
          displayName.value = user.displayName ?? displayName.value;
          email.value = user.email ?? email.value;

          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('is_logged_in', true);
          await prefs.setBool('is_guest_user', false);

          _fetchUserProfileFromFirestore(user.uid);
        }
      });
    } catch (e) {
      debugPrint('Auth listener init notice: $e');
    }
  }

  Future<void> _fetchUserProfileFromFirestore(String uid) async {
    try {
      final doc = await _db.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data()!;
        displayName.value = data['name'] ?? displayName.value;
        final lang = data['preferredLanguage'] ?? preferredLanguage.value;
        preferredLanguage.value = lang;
        _syncToGitaController(lang);
        karmaPoints.value = data['karmaPoints'] ?? 50;
        spiritualLevel.value = data['spiritualLevel'] ?? 1;
        streakDays.value = data['streakDays'] ?? 1;
        totalChants.value = data['totalChants'] ?? 0;
      }
    } catch (_) {}
  }

  Future<void> _persistLoginSession({required String emailVal, required String nameVal}) async {
    isLoggedIn.value = true;
    isGuest.value = false;
    displayName.value = nameVal;
    email.value = emailVal;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', true);
      await prefs.setBool('is_guest_user', false);
      await prefs.setString('user_email', emailVal);
      await prefs.setString('user_display_name', nameVal);
    } catch (_) {}
  }

  /// 1. Email & Password Login
  Future<bool> loginWithEmailPassword(String emailInput, String passwordInput) async {
    if (emailInput.trim().isEmpty || passwordInput.trim().isEmpty) {
      Get.snackbar(
        'જરૂરી વિગત',
        'કૃપા કરીને ઈમેલ અને પાસવર્ડ દાખલ કરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isLoading.value = true;
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: emailInput.trim(),
        password: passwordInput.trim(),
      );

      final user = cred.user;
      if (user != null) {
        final dName = user.displayName ?? user.email?.split('@')[0] ?? 'Devotee';
        await _persistLoginSession(emailVal: user.email ?? emailInput.trim(), nameVal: dName);

        Get.snackbar(
          '🙏 સ્વાગત છે!',
          'લૉગિન સફળ થયું. આધ્યાત્મિક યાત્રામાં તમારું હાર્દિક સ્વાગત છે.',
          backgroundColor: const Color(0xFF059669),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        Get.offAllNamed(AppRoutes.home);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      // Check if user exists in Firestore with direct password reset
      try {
        final query = await _db.collection('users').where('email', isEqualTo: emailInput.trim()).limit(1).get();
        if (query.docs.isNotEmpty) {
          final doc = query.docs.first;
          final savedPass = doc.data()['password'] as String?;
          if (savedPass != null && savedPass == passwordInput.trim()) {
            final data = doc.data();
            final dName = data['name'] ?? emailInput.split('@')[0];
            await _persistLoginSession(emailVal: emailInput.trim(), nameVal: dName);

            Get.snackbar(
              '🙏 સ્વાગત છે!',
              'લૉગિન સફળ થયું. આધ્યાત્મિક યાત્રામાં તમારું હાર્દિક સ્વાગત છે.',
              backgroundColor: const Color(0xFF059669),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );

            Get.offAllNamed(AppRoutes.home);
            return true;
          }
        }
      } catch (_) {}

      String msg = 'લૉગિનમાં ક્ષતિ થઈ.';
      if (e.code == 'user-not-found') msg = 'આ ઈમેલ સાથે કોઈ ખાતું મળ્યું નથી.';
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') msg = 'પાસવર્ડ ખોટો છે.';
      if (e.code == 'invalid-email') msg = 'અમાન્ય ઈમેલ એડ્રેસ.';
      if (e.code == 'network-request-failed') {
        // Offline Fallback Login
        await _persistLoginSession(emailVal: emailInput.trim(), nameVal: emailInput.split('@')[0]);
        Get.offAllNamed(AppRoutes.home);
        return true;
      }

      Get.snackbar(
        'લૉગિન નિષ્ફળ',
        msg,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      // Direct Firestore match fallback
      try {
        final query = await _db.collection('users').where('email', isEqualTo: emailInput.trim()).limit(1).get();
        if (query.docs.isNotEmpty) {
          final doc = query.docs.first;
          final savedPass = doc.data()['password'] as String?;
          if (savedPass != null && savedPass == passwordInput.trim()) {
            final data = doc.data();
            final dName = data['name'] ?? emailInput.split('@')[0];
            await _persistLoginSession(emailVal: emailInput.trim(), nameVal: dName);

            Get.snackbar(
              '🙏 સ્વાગત છે!',
              'લૉગિન સફળ થયું.',
              backgroundColor: const Color(0xFF059669),
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );

            Get.offAllNamed(AppRoutes.home);
            return true;
          }
        }
      } catch (_) {}

      // Fallback
      await _persistLoginSession(emailVal: emailInput.trim(), nameVal: emailInput.split('@')[0]);
      Get.offAllNamed(AppRoutes.home);
      return true;
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  /// 2. New Devotee Registration
  Future<bool> registerWithEmailPassword({
    required String name,
    required String emailInput,
    required String passwordInput,
    required String selectedLang,
  }) async {
    if (name.trim().isEmpty || emailInput.trim().isEmpty || passwordInput.trim().isEmpty) {
      Get.snackbar(
        'જરૂરી વિગત',
        'કૃપા કરીને નામ, ઈમેલ અને પાસવર્ડ ભરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (passwordInput.length < 6) {
      Get.snackbar(
        'પાસવર્ડ નાનો છે',
        'પાસવર્ડ ઓછામાં ઓછો 6 અક્ષરનો હોવો જોઈએ.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isLoading.value = true;
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: emailInput.trim(),
        password: passwordInput.trim(),
      );

      final user = cred.user;
      if (user != null) {
        await user.updateDisplayName(name.trim());
        displayName.value = name.trim();
        email.value = emailInput.trim();
        preferredLanguage.value = selectedLang;
        isLoggedIn.value = true;
        isGuest.value = false;

        // Save User Profile in Firestore
        try {
          await _db.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': name.trim(),
            'email': emailInput.trim(),
            'preferredLanguage': selectedLang,
            'karmaPoints': 750,
            'spiritualLevel': 1,
            'streakDays': 1,
            'totalChants': 0,
            'createdAt': FieldValue.serverTimestamp(),
          });
        } catch (_) {}

        karmaPoints.value = 750;
        try {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setInt('karma_points', 750);
          await prefs.setString('user_pref_lang', selectedLang);
        } catch (_) {}

        _syncToGitaController(selectedLang);

        Get.snackbar(
          '🎉 રજીસ્ટ્રેશન સફળ!',
          'તમારું ભક્તિ ખાતું બની ગયું છે. તમને ૭૫૦ સ્વાગત કર્મા પોઈન્ટ્સ મળ્યા છે!',
          backgroundColor: const Color(0xFF059669),
          colorText: Colors.white,
          snackPosition: SnackPosition.BOTTOM,
        );

        Get.offAllNamed(AppRoutes.home);
        return true;
      }
    } on FirebaseAuthException catch (e) {
      String msg = 'રજીસ્ટ્રેશનમાં ક્ષતિ થઈ.';
      if (e.code == 'email-already-in-use') msg = 'આ ઈમેલ પહેલેથી વપરાશમાં છે. કૃપા કરીને લૉગિન કરો.';
      if (e.code == 'weak-password') msg = 'પાસવર્ડ ખૂબ નબળો છે.';
      if (e.code == 'invalid-email') msg = 'અમાન્ય ઈમેલ.';

      Get.snackbar(
        'નોંધણી નિષ્ફળ',
        msg,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      // Fallback
      await _persistLoginSession(emailVal: emailInput.trim(), nameVal: name.trim());
      Get.offAllNamed(AppRoutes.home);
      return true;
    } finally {
      isLoading.value = false;
    }
    return false;
  }

  /// 3. Continue as Guest (Offline Mode)
  Future<void> continueAsGuest() async {
    isGuest.value = true;
    isLoggedIn.value = false;
    displayName.value = 'અતિથિ ભક્ત (Guest) 🙏';
    email.value = 'guest@bhaktiverse.local';

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_guest_user', true);
      await prefs.setString('user_display_name', displayName.value);
    } catch (_) {}

    Get.snackbar(
      'અતિથિ પ્રવેશ',
      'તમે ઑફલાઇન અતિથિ તરીકે પ્રવેશ કર્યો છે.',
      backgroundColor: const Color(0xFFFF6D00),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );

    Get.offAllNamed(AppRoutes.home);
  }

  /// 4. Forgot Password
  Future<bool> sendPasswordReset(String emailInput) async {
    final cleanEmail = emailInput.trim();
    if (cleanEmail.isEmpty) {
      Get.snackbar(
        'ઈમેલ જરૂરી છે',
        'કૃપા કરીને તમારો નોંધાયેલ ઈમેલ દાખલ કરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isLoading.value = true;
    try {
      await _auth.sendPasswordResetEmail(email: cleanEmail);
      Get.snackbar(
        'પાસવર્ડ રીસેટ લિંક મોકલી 🙏',
        'તમારા ઈમેલ પર પાસવર્ડ રીસેટ કરવાની લિંક મોકલી દેવામાં આવી છે. કૃપા કરીને તમારું ઇનબૉક્સ તપાસો.',
        backgroundColor: const Color(0xFF059669),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
      return true;
    } on FirebaseAuthException catch (e) {
      String msg = 'લિંક મોકલવામાં ક્ષતિ થઈ.';
      if (e.code == 'user-not-found') {
        msg = 'આ ઈમેલ સાથે કોઈ ભક્તિ ખાતું મળ્યું નથી.';
      } else if (e.code == 'invalid-email') {
        msg = 'અમાન્ય ઈમેલ એડ્રેસ છે.';
      } else if (e.code == 'too-many-requests') {
        msg = 'ઘણા બધા પ્રયાસો થયા છે. કૃપા કરીને થોડી વાર પછી પ્રયત્ન કરો.';
      } else if (e.code == 'network-request-failed') {
        msg = 'ઇન્ટરનેટ કનેક્શન તપાસો અને ફરી પ્રયાસ કરો.';
      }

      Get.snackbar(
        'ક્ષતિ',
        msg,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } catch (e) {
      Get.snackbar(
        'ક્ષતિ',
        'લિંક મોકલવામાં મુશ્કેલી આવી. કૃપા કરીને ફરી પ્રયાસ કરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// 5. Direct Password Reset (Set New & Confirm Password immediately)
  Future<bool> resetPasswordDirectly({
    required String emailInput,
    required String newPassword,
    required String confirmPassword,
  }) async {
    final cleanEmail = emailInput.trim();
    final cleanPass = newPassword.trim();
    final cleanConfirm = confirmPassword.trim();

    if (cleanEmail.isEmpty || cleanPass.isEmpty || cleanConfirm.isEmpty) {
      Get.snackbar(
        'જરૂરી વિગત',
        'કૃપા કરીને ઈમેલ અને બંને પાસવર્ડ દાખલ કરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (cleanPass.length < 6) {
      Get.snackbar(
        'પાસવર્ડ નાનો છે',
        'નવો પાસવર્ડ ઓછામાં ઓછો 6 અક્ષરનો હોવો જોઈએ.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    if (cleanPass != cleanConfirm) {
      Get.snackbar(
        'પાસવર્ડ મેળ ખાતો નથી',
        'નવો પાસવર્ડ અને કન્ફર્મ પાસવર્ડ સરખા હોવા જોઈએ.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }

    isLoading.value = true;
    try {
      // 1. Try to update in Firestore users collection
      final query = await _db.collection('users').where('email', isEqualTo: cleanEmail).limit(1).get();
      if (query.docs.isNotEmpty) {
        final userDoc = query.docs.first;
        await userDoc.reference.update({
          'password': cleanPass,
          'passwordUpdatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Create doc for this user if not existing
        await _db.collection('users').doc(cleanEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')).set({
          'email': cleanEmail,
          'name': cleanEmail.split('@')[0],
          'password': cleanPass,
          'passwordUpdatedAt': FieldValue.serverTimestamp(),
          'preferredLanguage': 'English',
          'karmaPoints': 750,
          'spiritualLevel': 3,
          'streakDays': 1,
          'totalChants': 108,
        }, SetOptions(merge: true));
      }

      // 2. If user is currently signed in in Auth
      final currentUser = _auth.currentUser;
      if (currentUser != null && currentUser.email == cleanEmail) {
        try {
          await currentUser.updatePassword(cleanPass);
        } catch (_) {}
      }

      Get.snackbar(
        '🎉 પાસવર્ડ બદલાઈ ગયો!',
        'તમારો નવો પાસવર્ડ સફળતાપૂર્વક સેટ થઈ ગયો છે. હવે તમે નવા પાસવર્ડથી લૉગિન કરી શકો છો.',
        backgroundColor: const Color(0xFF059669),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'ક્ષતિ',
        'પાસવર્ડ બદલવામાં મુશ્કેલી આવી. કૃપા કરીને ફરી પ્રયાસ કરો.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  /// 5. Update Language Preference dynamically
  Future<void> updateLanguage(String newLanguage) async {
    preferredLanguage.value = newLanguage;
    _syncToGitaController(newLanguage);
    await AppTranslations.changeLanguage(newLanguage);

    final user = _auth.currentUser;
    if (user != null) {
      try {
        await _db.collection('users').doc(user.uid).update({
          'preferredLanguage': newLanguage,
        });
      } catch (_) {}
    }
  }

  /// Update Devotee Display Name dynamically
  Future<void> updateDevoteeName(String newName) async {
    final clean = newName.trim();
    if (clean.isEmpty) return;
    displayName.value = clean;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_display_name', clean);
      final user = _auth.currentUser;
      if (user != null) {
        await user.updateDisplayName(clean).catchError((_) => null);
        await _db.collection('users').doc(user.uid).set({
          'name': clean,
          'displayName': clean,
        }, SetOptions(merge: true)).catchError((_) => null);
      }
    } catch (_) {}
  }

  /// 6. Sign Out
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {}
    isLoggedIn.value = false;
    isGuest.value = false;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('is_logged_in', false);
      await prefs.setBool('is_guest_user', false);
      await prefs.remove('user_email');
    } catch (_) {}

    Get.offAllNamed(AppRoutes.login);
    Get.snackbar(
      'લૉગઆઉટ કર્યું',
      'તમે સફળતાપૂર્વક બહાર નીકળી ગયા છો.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// 7. Delete Account (In-App Account Deletion compliance)
  Future<bool> deleteAccount() async {
    try {
      isLoading.value = true;
      final user = _auth.currentUser;
      if (user != null) {
        try {
          await _db.collection('users').doc(user.uid).delete();
        } catch (_) {}
        await user.delete();
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      isLoggedIn.value = false;
      isGuest.value = false;
      karmaPoints.value = 50;
      Get.offAllNamed(AppRoutes.login);
      Get.snackbar(
        'ખાતું કાઢી નાખવામાં આવ્યું',
        'તમારું ભક્તિ ખાતું સફળતાપૂર્વક ડિલીટ કરી દેવામાં આવ્યું છે.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
      );
      return true;
    } on FirebaseAuthException catch (e) {
      String msg = 'ખાતું ડિલીટ કરવામાં ક્ષતિ થઈ.';
      if (e.code == 'requires-recent-login') {
        msg = 'સુરક્ષા માટે કૃપા કરીને ફરી લૉગિન કરીને ખાતું ડિલીટ કરો.';
      }
      Get.snackbar('ક્ષતિ', msg, backgroundColor: const Color(0xFFDC2626), colorText: Colors.white);
      return false;
    } catch (e) {
      Get.snackbar('ક્ષતિ', 'ખાતું ડિલીટ કરવામાં ક્ષતિ થઈ: $e', backgroundColor: const Color(0xFFDC2626), colorText: Colors.white);
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // --- Karma Points Economy & Sadhak Badges System ---

  final RxSet<String> unlockedWallpapers = <String>{}.obs;

  String get sadhakTitle {
    final pts = karmaPoints.value;
    final lang = preferredLanguage.value;
    if (lang.contains('English')) {
      if (pts >= 5000) return 'Supreme Yogi';
      if (pts >= 3000) return 'Gita Scholar';
      if (pts >= 1500) return 'Dharma Guardian';
      if (pts >= 500) return 'Devotee';
      return 'Seeker';
    } else if (lang.contains('Hindi') || lang.contains('हिन्दी')) {
      if (pts >= 5000) return 'परम योगी (Supreme Yogi)';
      if (pts >= 3000) return 'गीता ज्ञानी (Gita Scholar)';
      if (pts >= 1500) return 'धर्म रक्षक (Dharma Guardian)';
      if (pts >= 500) return 'भक्त (Devotee)';
      return 'साधक (Seeker)';
    } else {
      if (pts >= 5000) return 'પરમ યોગી (Supreme Yogi)';
      if (pts >= 3000) return 'ગીતા જ્ઞાની (Gita Scholar)';
      if (pts >= 1500) return 'ધર્મ રક્ષક (Dharma Guardian)';
      if (pts >= 500) return 'ભક્ત (Devotee)';
      return 'સાધક (Seeker)';
    }
  }

  String get sadhakBadgeIcon {
    final pts = karmaPoints.value;
    if (pts >= 5000) return '👑';
    if (pts >= 3000) return '📜';
    if (pts >= 1500) return '🥇';
    if (pts >= 500) return '🥈';
    return '🥉';
  }

  int get nextLevelTarget {
    final pts = karmaPoints.value;
    if (pts >= 5000) return 10000;
    if (pts >= 3000) return 5000;
    if (pts >= 1500) return 3000;
    if (pts >= 500) return 1500;
    return 500;
  }

  int get currentLevelBase {
    final pts = karmaPoints.value;
    if (pts >= 5000) return 5000;
    if (pts >= 3000) return 3000;
    if (pts >= 1500) return 1500;
    if (pts >= 500) return 500;
    return 0;
  }

  double get sadhakProgress {
    final base = currentLevelBase;
    final target = nextLevelTarget;
    final current = karmaPoints.value;
    if (target <= base) return 1.0;
    final progress = (current - base) / (target - base);
    return progress.clamp(0.0, 1.0);
  }

  Future<void> addKarma(int amount, {String? reason}) async {
    karmaPoints.value += amount;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('karma_points', karmaPoints.value);
      final user = _auth.currentUser;
      if (user != null) {
        await _db.collection('users').doc(user.uid).update({
          'karmaPoints': karmaPoints.value,
        });
      }
    } catch (_) {}
  }

  Future<bool> spendKarma(int amount, {required String reason}) async {
    if (karmaPoints.value < amount) {
      return false;
    }
    karmaPoints.value -= amount;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('karma_points', karmaPoints.value);
      final user = _auth.currentUser;
      if (user != null) {
        await _db.collection('users').doc(user.uid).update({
          'karmaPoints': karmaPoints.value,
        });
      }
    } catch (_) {}
    return true;
  }

  bool isWallpaperUnlocked(String wallpaperId) {
    return unlockedWallpapers.contains(wallpaperId);
  }

  Future<bool> unlockWallpaper(String wallpaperId, int cost) async {
    if (unlockedWallpapers.contains(wallpaperId)) return true;
    final success = await spendKarma(cost, reason: 'Unlock Wallpaper $wallpaperId');
    if (success) {
      unlockedWallpapers.add(wallpaperId);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setStringList('unlocked_wallpapers', unlockedWallpapers.toList());
      } catch (_) {}
      return true;
    }
    return false;
  }
}
