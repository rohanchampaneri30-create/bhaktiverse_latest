import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/gita_data_service.dart';

enum GitaMode { read, listen, syncBoth }

class GitaController extends GetxController with WidgetsBindingObserver {
  static GitaController get to => Get.isRegistered<GitaController>()
      ? Get.find<GitaController>()
      : Get.put(GitaController());

  // Dynamic Data Observables (Synced with Firestore & Local Offline Storage)
  final RxList<Map<String, dynamic>> chapters = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, dynamic>> dilemmas = <Map<String, dynamic>>[].obs;
  final RxMap<int, List<Map<String, dynamic>>> chapterVerses =
      <int, List<Map<String, dynamic>>>{}.obs;

  // Firebase Live Sync States
  final RxBool isFirebaseConnected = false.obs;
  final RxBool isSeedingToFirebase = false.obs;
  final RxString firestoreSyncStatus =
      'Local Offline Ready (No External APIs)'.obs;

  // State Observables
  final RxInt selectedChapter = 1.obs;
  final RxInt currentVerseIndex = 1.obs; // 1-indexed verse number
  final Rx<GitaMode> mode = GitaMode.syncBoth.obs;
  final RxString selectedLanguage =
      'english'.obs; // 'gujarati', 'hindi', 'english'
  final RxBool isPlaying = false.obs;
  final RxDouble playbackSpeed = 1.0.obs;
  final RxDouble fontSize = 16.0.obs;
  final RxBool isAutoPlayNext = true.obs;
  final RxBool isLooping = false.obs;
  final RxBool reciteSanskritFirst =
      true.obs; // Recites Sanskrit Shloka then Translation

  // Bookmarks and Notes
  final RxSet<String> bookmarks = <String>{}.obs;
  final RxMap<String, String> userNotes = <String, String>{}.obs;

  // Last Read / Listened History
  final RxInt lastReadChapter = 2.obs;
  final RxInt lastReadVerse = 47.obs;
  final RxString lastReadChapterName = 'Sankhya Yoga'.obs;

  // 24-Hour Rewarded Ad Chapter Pass System & 5-Shloka Batch Unlock System
  final RxMap<int, int> chapterUnlockExpiry = <int, int>{}.obs;
  final RxMap<int, int> chapterUnlockedVerseLimit = <int, int>{}.obs;

  // Text-To-Speech Engine (100% Offline)
  final FlutterTts flutterTts = FlutterTts();
  final RxDouble audioProgress = 0.0.obs;
  final RxString ttsStatus = 'idle'.obs;

  StreamSubscription? _chaptersSubscription;
  StreamSubscription? _dilemmasSubscription;
  StreamSubscription? _versesSubscription;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _initTts();
    _loadLocalDefaults();
    _loadPreferences();
    _initFirebaseSync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      stopAudio();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    flutterTts.stop();
    _chaptersSubscription?.cancel();
    _dilemmasSubscription?.cancel();
    _versesSubscription?.cancel();
    super.onClose();
  }

  /// Initialize Native Text-To-Speech (Works 100% Offline on device)
  void _initTts() {
    Future.microtask(() async {
      try {
        await flutterTts.setPitch(0.95); // Deep and peaceful divine tone
        await _applySpeechRate(playbackSpeed.value);

        flutterTts.setStartHandler(() {
          isPlaying.value = true;
          ttsStatus.value = 'playing';
        });

        flutterTts.setCompletionHandler(() {
          audioProgress.value = 1.0;
          if (isLooping.value) {
            startAudioFromVerse(selectedChapter.value, currentVerseIndex.value);
          } else if (isAutoPlayNext.value) {
            final total = _getCurrentTotalVerses();
            final nextNo = currentVerseIndex.value + 1;
            if (nextNo <= total) {
              if (!isVerseAccessible(selectedChapter.value, nextNo)) {
                // Next verse is locked: Stop audio immediately!
                stopAudio();
                currentVerseIndex.value = nextNo;
                saveProgress(
                  selectedChapter.value,
                  nextNo,
                  'Adhyay ${selectedChapter.value}',
                );
              } else {
                nextVerse(totalVerses: total);
              }
            } else {
              isPlaying.value = false;
              ttsStatus.value = 'completed';
            }
          } else {
            isPlaying.value = false;
            ttsStatus.value = 'stopped';
          }
        });

        flutterTts.setErrorHandler((msg) {
          debugPrint('TTS notice: $msg');
          isPlaying.value = false;
        });

        flutterTts.setProgressHandler((text, start, end, word) {
          if (text.isNotEmpty) {
            final p = (end / text.length).clamp(0.0, 1.0);
            audioProgress.value = p;
          }
        });
      } catch (e) {
        debugPrint('TTS init notice: $e');
      }
    });
  }

  Future<void> _applySpeechRate(double speed) async {
    try {
      double ttsRate = 0.45;
      if (speed == 0.8) ttsRate = 0.38;
      if (speed == 1.25) ttsRate = 0.55;
      if (speed == 1.5) ttsRate = 0.65;
      await flutterTts.setSpeechRate(ttsRate);
    } catch (_) {}
  }

  int _getCurrentTotalVerses() {
    final ch = chapters.firstWhere(
      (c) => c['no'] == selectedChapter.value,
      orElse: () => {'verses': 47},
    );
    return ch['verses'] as int? ?? 47;
  }

  /// 1. Instantly load local data so UI is 0ms responsive offline
  void _loadLocalDefaults() {
    chapters.assignAll(GitaDataService.chapters);
    dilemmas.assignAll(GitaDataService.dilemmas);
    chapterVerses.assignAll(GitaDataService.chapterVerses);
  }

  /// 2. Real-time Firebase Firestore synchronization (Offline Persistence Enabled)
  Future<void> _initFirebaseSync() async {
    try {
      final db = FirebaseFirestore.instance;

      // Sync 18 Chapters dynamically from Firestore
      _chaptersSubscription = db
          .collection('gita_chapters')
          .orderBy('no')
          .snapshots()
          .listen(
            (snapshot) {
              if (snapshot.docs.isNotEmpty) {
                final List<Map<String, dynamic>> dynamicChapters = snapshot.docs
                    .map((doc) {
                      final data = doc.data();
                      return {
                        'no': data['no'] ?? int.tryParse(doc.id) ?? 1,
                        'name': data['name'] ?? '',
                        'sanskrit': data['sanskrit'] ?? '',
                        'gujaratiName':
                            data['gujaratiName'] ?? data['name'] ?? '',
                        'hindiName': data['hindiName'] ?? data['name'] ?? '',
                        'verses': data['verses'] ?? 47,
                        'category': data['category'] ?? 'Karma Yoga',
                        'summary': data['summary'] ?? '',
                        'gujaratiSummary':
                            data['gujaratiSummary'] ?? data['summary'] ?? '',
                        'hindiSummary':
                            data['hindiSummary'] ?? data['summary'] ?? '',
                        'audioUrl': data['audioUrl'] ?? '',
                      };
                    })
                    .toList();

                chapters.assignAll(dynamicChapters);
                isFirebaseConnected.value = true;
                firestoreSyncStatus.value =
                    'Live Sync with Firebase Firestore ✨';
              }
            },
            onError: (err) {
              debugPrint('Firestore chapters sync notice: $err');
              isFirebaseConnected.value = false;
            },
          );

      // Sync Krishna Guidance / Dilemmas dynamically from Firestore
      _dilemmasSubscription = db
          .collection('krishna_guidance')
          .snapshots()
          .listen((snapshot) {
            if (snapshot.docs.isNotEmpty) {
              final List<Map<String, dynamic>> dynamicDilemmas = snapshot.docs
                  .map((doc) {
                    final data = doc.data();
                    return {
                      'id': doc.id,
                      'mood': data['mood'] ?? '',
                      'icon': data['icon'] ?? '🪷',
                      'color': data['color'] is int
                          ? data['color']
                          : int.tryParse(
                                  data['color']?.toString() ?? '0xFFFF6D00',
                                ) ??
                                0xFFFF6D00,
                      'chapter': data['chapter'] ?? 2,
                      'verse': data['verse'] ?? 47,
                      'shloka': data['shloka'] ?? '',
                      'gujaratiGuidance': data['gujaratiGuidance'] ?? '',
                      'hindiGuidance': data['hindiGuidance'] ?? '',
                      'englishGuidance': data['englishGuidance'] ?? '',
                    };
                  })
                  .toList();

              dilemmas.assignAll(dynamicDilemmas);
            }
          }, onError: (_) {});

      // Sync Custom & Detailed Verses dynamically from Firestore
      _versesSubscription = db.collection('gita_verses').snapshots().listen((
        snapshot,
      ) {
        if (snapshot.docs.isNotEmpty) {
          final Map<int, List<Map<String, dynamic>>> dynamicVerses = {};
          GitaDataService.chapterVerses.forEach((key, val) {
            dynamicVerses[key] = List<Map<String, dynamic>>.from(val);
          });

          for (var doc in snapshot.docs) {
            final data = doc.data();
            final ch = data['chapterNo'] as int? ?? 2;
            final list = dynamicVerses.putIfAbsent(
              ch,
              () => <Map<String, dynamic>>[],
            );
            final vNo = data['verseNo'] as int? ?? 1;

            final idx = list.indexWhere((item) => item['verseNo'] == vNo);
            final verseMap = {
              'verseNo': vNo,
              'sanskrit': data['sanskrit'] ?? '',
              'transliteration': data['transliteration'] ?? '',
              'gujarati': data['gujarati'] ?? '',
              'gujaratiTatparya': data['gujaratiTatparya'] ?? '',
              'hindi': data['hindi'] ?? '',
              'hindiTatparya': data['hindiTatparya'] ?? '',
              'english': data['english'] ?? '',
              'englishTatparya': data['englishTatparya'] ?? '',
              'padachhed': data['padachhed'] ?? '',
              'wordMeanings': data['wordMeanings'] ?? '',
              'krishnaMessage': data['krishnaMessage'] ?? '',
              'hindiMessage': data['hindiMessage'] ?? '',
              'englishMessage': data['englishMessage'] ?? '',
              'audioUrl': data['audioUrl'] ?? '',
            };

            if (idx != -1) {
              list[idx] = verseMap;
            } else {
              list.add(verseMap);
            }
            dynamicVerses[ch] = list;
          }
          chapterVerses.assignAll(dynamicVerses);
        }
      }, onError: (_) {});
    } catch (e) {
      debugPrint('Firebase not yet initialized: $e');
    }
  }

  /// 3. Push All 18 Detailed Chapters, Shlokas & Dilemmas to Firebase Firestore with 1-Click
  Future<void> seedAllDataToFirebase() async {
    isSeedingToFirebase.value = true;
    try {
      final db = FirebaseFirestore.instance;
      final batch = db.batch();

      // 1. Seed Chapters
      for (var ch in GitaDataService.chapters) {
        final docRef = db.collection('gita_chapters').doc('${ch['no']}');
        batch.set(docRef, ch, SetOptions(merge: true));
      }

      // 2. Seed Dilemmas
      for (var d in GitaDataService.dilemmas) {
        final docRef = db
            .collection('krishna_guidance')
            .doc(d['id'].toString());
        batch.set(docRef, d, SetOptions(merge: true));
      }

      // 3. Seed Verses with Word-by-Word Breakdown and Commentaries
      GitaDataService.chapterVerses.forEach((chNo, verses) {
        for (var v in verses) {
          final docRef = db
              .collection('gita_verses')
              .doc('ch_${chNo}_v_${v['verseNo']}');
          batch.set(docRef, {'chapterNo': chNo, ...v}, SetOptions(merge: true));
        }
      });

      await batch.commit();
      isFirebaseConnected.value = true;
      firestoreSyncStatus.value =
          'All 18 Adhyayas & Shlokas seeded to Firebase! 🎉';

      Get.snackbar(
        '🔥 Firebase Synced Successfully!',
        'તમામ ૧૮ અધ્યાય, શ્લોકો અને માર્ગદર્શન Firebase Firestore માં અપલોડ થઈ ગયા છે. હવે તમે Firebase Console માંથી ગમે ત્યારે બદલાવ કરી શકો છો.',
        backgroundColor: const Color(0xFFFF6D00),
        colorText: const Color(0xFFFFFFFF),
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar(
        'Firebase Error',
        'કનેક્શનમાં ક્ષતિ: $e\nકૃપા કરીને ખાતરી કરો કે google-services.json ઉમેરેલ છે.',
        backgroundColor: const Color(0xFFDC2626),
        colorText: const Color(0xFFFFFFFF),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isSeedingToFirebase.value = false;
    }
  }

  List<Map<String, dynamic>> getVersesForChapter(
    int chapterNo, {
    int? totalVersesCount,
  }) {
    final count =
        totalVersesCount ?? GitaDataService.getTotalVersesForChapter(chapterNo);

    final existingList = chapterVerses[chapterNo] ?? [];
    final Map<int, Map<String, dynamic>> existingMap = {
      for (var v in existingList)
        if (v['verseNo'] is int) v['verseNo'] as int: v,
    };

    return List.generate(count, (i) {
      final vNo = i + 1;
      if (existingMap.containsKey(vNo)) {
        return existingMap[vNo]!;
      }
      return GitaDataService.getVerseDetail(chapterNo, vNo);
    });
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      selectedLanguage.value = prefs.getString('gita_lang') ?? 'english';
      lastReadChapter.value = prefs.getInt('last_chapter') ?? 2;
      lastReadVerse.value = prefs.getInt('last_verse') ?? 47;
      fontSize.value = prefs.getDouble('gita_font_size') ?? 16.0;

      // Load 24-hour chapter passes & verse limits
      for (int i = 1; i <= 18; i++) {
        final exp = prefs.getInt('ch_${i}_unlock_expiry');
        if (exp != null && exp > DateTime.now().millisecondsSinceEpoch) {
          chapterUnlockExpiry[i] = exp;
        }
        final limit = prefs.getInt('ch_${i}_unlocked_limit');
        if (limit != null) {
          chapterUnlockedVerseLimit[i] = limit;
        }
      }
    } catch (_) {}
  }

  static const int freeVersesPerChapter = 2;
  static const int versesPerAdUnlock = 5;

  /// Determines if a specific verse is unlocked and accessible
  bool isVerseAccessible(int chapterNo, int verseNo) {
    if (verseNo <= freeVersesPerChapter)
      return true; // First 2 Shlokas are ALWAYS Free
    if (isChapterUnlocked(chapterNo))
      return true; // 24-Hour full chapter pass unlocked
    final limit = chapterUnlockedVerseLimit[chapterNo] ?? freeVersesPerChapter;
    return verseNo <= limit;
  }

  /// Get the current highest unlocked verse number for a chapter
  int getUnlockedVerseLimit(int chapterNo) {
    if (isChapterUnlocked(chapterNo)) {
      return GitaDataService.getTotalVersesForChapter(chapterNo);
    }
    return chapterUnlockedVerseLimit[chapterNo] ?? freeVersesPerChapter;
  }

  /// Unlocks next batch of 5 verses for a chapter
  Future<int> unlockNextVersesBatch(
    int chapterNo, {
    int batchSize = 5,
    int? targetVerse,
  }) async {
    final currentLimit =
        chapterUnlockedVerseLimit[chapterNo] ?? freeVersesPerChapter;
    final base = (targetVerse != null && targetVerse > currentLimit)
        ? (targetVerse - 1)
        : currentLimit;
    final total = GitaDataService.getTotalVersesForChapter(chapterNo);
    final newLimit = (base + batchSize).clamp(freeVersesPerChapter, total);
    chapterUnlockedVerseLimit[chapterNo] = newLimit;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('ch_${chapterNo}_unlocked_limit', newLimit);
    } catch (_) {}
    return newLimit;
  }

  bool isChapterUnlocked(int chapterNo) {
    final expiry = chapterUnlockExpiry[chapterNo];
    if (expiry == null) return false;
    return DateTime.now().millisecondsSinceEpoch < expiry;
  }

  Future<void> unlockChapterFor24Hours(int chapterNo) async {
    final expireAt = DateTime.now()
        .add(const Duration(hours: 24))
        .millisecondsSinceEpoch;
    chapterUnlockExpiry[chapterNo] = expireAt;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('ch_${chapterNo}_unlock_expiry', expireAt);
    } catch (_) {}
  }

  String getRemainingUnlockTime(int chapterNo) {
    final expiry = chapterUnlockExpiry[chapterNo];
    if (expiry == null) return '';
    final remainingMs = expiry - DateTime.now().millisecondsSinceEpoch;
    if (remainingMs <= 0) return '';
    final remainingHours = (remainingMs / (1000 * 60 * 60)).floor();
    final remainingMins = ((remainingMs % (1000 * 60 * 60)) / (1000 * 60))
        .floor();
    if (remainingHours > 0) {
      return '$remainingHours કલાક $remainingMins મિનિટ બાકી';
    }
    return '$remainingMins મિનિટ બાકી';
  }

  Future<void> saveProgress(int chapter, int verse, String chapterName) async {
    lastReadChapter.value = chapter;
    lastReadVerse.value = verse;
    lastReadChapterName.value = chapterName;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('last_chapter', chapter);
      await prefs.setInt('last_verse', verse);
    } catch (_) {}
  }

  void setLanguage(String lang) async {
    selectedLanguage.value = lang;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('gita_lang', lang);
    } catch (_) {}

    // If currently reciting, restart in newly selected language
    if (isPlaying.value) {
      startAudioFromVerse(selectedChapter.value, currentVerseIndex.value);
    }
  }

  void syncLanguageFromUserPreference(String lang) {
    final lower = lang.toLowerCase();
    if (lower.contains('guj') || lower.contains('ગુજ')) {
      selectedLanguage.value = 'gujarati';
    } else if (lower.contains('hin') ||
        lower.contains('હિન્') ||
        lower.contains('हिन्')) {
      selectedLanguage.value = 'hindi';
    } else {
      selectedLanguage.value = 'english';
    }
  }

  void setMode(GitaMode newMode) {
    mode.value = newMode;
  }

  Future<void> pauseAudio() async {
    await stopAudio();
  }

  Future<void> stopAudio() async {
    try {
      await flutterTts.stop();
      isPlaying.value = false;
      ttsStatus.value = 'stopped';
    } catch (_) {}
  }

  void setFontSize(double size) async {
    fontSize.value = size;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('gita_font_size', size);
    } catch (_) {}
  }

  void toggleBookmark(String verseKey) {
    if (bookmarks.contains(verseKey)) {
      bookmarks.remove(verseKey);
      Get.snackbar(
        'બુકમાર્ક હટાવ્યું',
        'શ્લોક બુકમાર્ક લિસ્ટમાંથી દૂર કર્યો',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    } else {
      bookmarks.add(verseKey);
      Get.snackbar(
        '🙏 શ્લોક બુકમાર્ક કર્યો',
        'તમારા આધ્યાત્મિક સંગ્રહમાં સાચવ્યો',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 1),
      );
    }
  }

  bool isBookmarked(String verseKey) => bookmarks.contains(verseKey);

  void saveNote(String verseKey, String note) {
    userNotes[verseKey] = note;
    Get.snackbar(
      'નોંધ સાચવી લીધી',
      'આ શ્લોક પર તમારું મનન અને નોંધ સાચવી લેવામાં આવી છે.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  // Real Multilingual Text-To-Speech (TTS) Engine with Full Detail Narration
  Future<void> startAudioFromVerse(
    int chapterNo,
    int verseNo, {
    int totalVersesInChapter = 47,
  }) async {
    selectedChapter.value = chapterNo;
    currentVerseIndex.value = verseNo;
    try {
      await flutterTts.stop();
    } catch (_) {}

    // Check monetization / lock access
    if (!isVerseAccessible(chapterNo, verseNo)) {
      isPlaying.value = false;
      ttsStatus.value = 'locked';
      return;
    }

    // Fetch current verse data
    final verses = getVersesForChapter(
      chapterNo,
      totalVersesCount: totalVersesInChapter,
    );
    final verse = verses.firstWhere(
      (v) => v['verseNo'] == verseNo,
      orElse: () => verses.first,
    );

    final sanskrit = verse['sanskrit'] as String? ?? '';
    final gujarati = verse['gujarati'] as String? ?? '';
    final hindi = verse['hindi'] as String? ?? '';
    final english = verse['english'] as String? ?? '';

    saveProgress(chapterNo, verseNo, 'Adhyay $chapterNo');

    isPlaying.value = true;

    try {
      final lang = selectedLanguage.value;

      if (lang == 'gujarati') {
        await flutterTts.setLanguage('gu-IN');
        final textToSpeak = reciteSanskritFirst.value
            ? '$sanskrit ... અર્થ: $gujarati'
            : gujarati;
        await flutterTts.speak(textToSpeak);
      } else if (lang == 'hindi') {
        await flutterTts.setLanguage('hi-IN');
        final textToSpeak = reciteSanskritFirst.value
            ? '$sanskrit ... अर्थ: $hindi'
            : hindi;
        await flutterTts.speak(textToSpeak);
      } else {
        await flutterTts.setLanguage('en-IN');
        final textToSpeak = reciteSanskritFirst.value
            ? 'Chapter $chapterNo Verse $verseNo ... $english'
            : english;
        await flutterTts.speak(textToSpeak);
      }
    } catch (e) {
      debugPrint('TTS Speak Error: $e');
      try {
        await flutterTts.speak(gujarati);
      } catch (_) {}
    }
  }

  Future<void> togglePlayPause({int totalVerses = 47}) async {
    if (isPlaying.value) {
      await stopAudio();
    } else {
      if (!isVerseAccessible(selectedChapter.value, currentVerseIndex.value)) {
        await stopAudio();
        return;
      }
      await startAudioFromVerse(
        selectedChapter.value,
        currentVerseIndex.value,
        totalVersesInChapter: totalVerses,
      );
    }
  }

  Future<void> jumpToVerse(int verseNo, {int totalVerses = 47}) async {
    currentVerseIndex.value = verseNo;
    if (isPlaying.value) {
      if (!isVerseAccessible(selectedChapter.value, verseNo)) {
        await stopAudio();
      } else {
        await startAudioFromVerse(
          selectedChapter.value,
          verseNo,
          totalVersesInChapter: totalVerses,
        );
      }
    }
    saveProgress(
      selectedChapter.value,
      verseNo,
      'Adhyay ${selectedChapter.value}',
    );
  }

  void nextVerse({int totalVerses = 47}) {
    if (currentVerseIndex.value < totalVerses) {
      jumpToVerse(currentVerseIndex.value + 1, totalVerses: totalVerses);
    }
  }

  void prevVerse({int totalVerses = 47}) {
    if (currentVerseIndex.value > 1) {
      jumpToVerse(currentVerseIndex.value - 1, totalVerses: totalVerses);
    }
  }

  void toggleLoop() {
    isLooping.value = !isLooping.value;
  }

  Future<void> setPlaybackSpeed(double speed) async {
    playbackSpeed.value = speed;
    await _applySpeechRate(speed);
    if (isPlaying.value) {
      startAudioFromVerse(selectedChapter.value, currentVerseIndex.value);
    }
  }
}
