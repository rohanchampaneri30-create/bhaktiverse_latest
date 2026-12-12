import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DevotionalAudioController extends GetxController
    with WidgetsBindingObserver {
  static DevotionalAudioController get to =>
      Get.isRegistered<DevotionalAudioController>()
      ? Get.find<DevotionalAudioController>()
      : Get.put(DevotionalAudioController(), permanent: true);

  // Observables
  final RxList<Map<String, dynamic>> tracks = <Map<String, dynamic>>[].obs;
  final RxList<String> categories = <String>[
    'All Sacred',
    'Aartis',
    'Bhajans',
    'Mantras',
    'Stotras',
    'Kirtan',
  ].obs;

  final RxInt activeCategoryIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final Rxn<Map<String, dynamic>> currentTrack = Rxn<Map<String, dynamic>>();
  final RxBool isPlaying = false.obs;
  final RxDouble playbackProgress = 0.0.obs;
  final RxInt currentSeconds = 0.obs;
  final RxInt totalDurationSeconds = 300.obs;
  final RxBool isLooping = false.obs;
  final RxBool isBuffering = false.obs;
  final RxSet<String> favoriteTrackIds = <String>{'track_1', 'track_2'}.obs;

  AudioPlayer? _audioPlayer;
  FlutterTts? _flutterTts;
  bool _isTtsFallbackActive = false;
  Timer? _simulatedTimer;
  StreamSubscription? _positionSub;
  StreamSubscription? _durationSub;
  StreamSubscription? _playerCompleteSub;
  StreamSubscription? _playerStateSub;

  DevotionalAudioController() {
    _loadLocalDefaults();
    _initAudioEngine();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _loadLocalDefaults();
    _initAudioEngine();
    _loadPreferences();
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

  void _initAudioEngine() {
    if (_audioPlayer != null) return;
    try {
      _audioPlayer = AudioPlayer();
      _audioPlayer?.setVolume(1.0).catchError((_) {});
      _audioPlayer
          ?.setAudioContext(
            AudioContext(
              android: const AudioContextAndroid(
                isSpeakerphoneOn: false,
                stayAwake: true,
                contentType: AndroidContentType.music,
                usageType: AndroidUsageType.media,
                audioFocus: AndroidAudioFocus.gain,
              ),
              iOS: AudioContextIOS(
                category: AVAudioSessionCategory.playback,
                options: const {AVAudioSessionOptions.mixWithOthers},
              ),
            ),
          )
          .catchError((_) {});

      _flutterTts = FlutterTts();

      try {
        _flutterTts?.setLanguage("hi-IN").catchError((_) => null);
        _flutterTts?.setPitch(0.95).catchError((_) => null);
        _flutterTts?.setSpeechRate(0.42).catchError((_) => null);
      } catch (_) {}

      _positionSub = _audioPlayer?.onPositionChanged.listen((pos) {
        currentSeconds.value = pos.inSeconds;
        if (totalDurationSeconds.value > 0) {
          playbackProgress.value = (pos.inSeconds / totalDurationSeconds.value)
              .clamp(0.0, 1.0);
        }
      }, onError: (_) {});

      _durationSub = _audioPlayer?.onDurationChanged.listen((dur) {
        if (dur.inSeconds > 0) {
          totalDurationSeconds.value = dur.inSeconds;
        }
      }, onError: (_) {});

      _playerCompleteSub = _audioPlayer?.onPlayerComplete.listen((_) {
        if (isLooping.value && currentTrack.value != null) {
          playTrack(currentTrack.value!, forceRestart: true);
        } else {
          playNext();
        }
      }, onError: (_) {});

      _playerStateSub = _audioPlayer?.onPlayerStateChanged.listen((state) {
        isPlaying.value = (state == PlayerState.playing);
      }, onError: (_) {});
    } catch (e) {
      debugPrint('Audio engine init note: $e');
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _simulatedTimer?.cancel();
    _positionSub?.cancel();
    _durationSub?.cancel();
    _playerCompleteSub?.cancel();
    _playerStateSub?.cancel();
    try {
      _audioPlayer?.dispose();
      _flutterTts?.stop();
    } catch (_) {}
    super.onClose();
  }

  // Curated Sacred Devotional Library played directly from local assets/audio/
  static final List<Map<String, dynamic>> defaultTracks = [
    {
      'id': 'track_1',
      'title': 'અચ્યુતમ કેશવમ્ (Achyutam Keshavam)',
      'hindiTitle': 'अच्युतं केशवं कृष्ण दामोदरं',
      'englishTitle': 'Achyutam Keshavam Krishna Damodaram',
      'artist': 'નીતિન દેવકા (Nitin Devka)',
      'category': 'Bhajans',
      'deity': 'Krishna',
      'duration': '6:01',
      'durationSeconds': 361,
      'icon': '🪈',
      'audioAsset': 'audio/achyutam_keshavam.mp3',
      'gradient': [0xFFFF7A00, 0xFFFFB300],
      'sanskrit':
          'अच्युतं केशवं रामनारायणं कृष्णदामोदरं वासुदेवं हरिम् ।\nश्रीधरं माधवं गोपिकावल्लभं जानकीनायकं रामचंद्रं भजे ॥',
      'gujaratiLyrics':
          'અચ્યુતં કેશવં રામનારાયણં કૃષ્ણદામોદરં વાસુદેવં હરિમ્ ।\nશ્રીધરં માધવં ગોપિકાવલ્લભં જાનકીનાયકં રામચંદ્રં ભજે ॥',
      'meaning':
          'જે સદા અચ્યુત છે, કેશવ છે, રામ અને નારાયણ છે, તે શ્રીકૃષ્ણ અને શ્રીરામચંદ્રનું હું ભક્તિભાવપૂર્વક ધ્યાન ધરું છું.',
    },
    {
      'id': 'track_2',
      'title': 'પ્રાતઃ ગાયત્રી મહામંત્ર (Gayatri Mantra)',
      'hindiTitle': 'प्रातः गायत्री महामंत्र',
      'englishTitle': 'Morning Gayatri Mahamantra',
      'artist': 'અનુરાધા પૌડવાલ & ઋષિ વૃંદ',
      'category': 'Mantras',
      'deity': 'Gayatri',
      'duration': '25:17',
      'durationSeconds': 1517,
      'icon': '🕉️',
      'audioAsset': 'audio/gayatri_mantra.mp3',
      'gradient': [0xFF7928CA, 0xFFA855F7],
      'sanskrit':
          'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात् ॥',
      'gujaratiLyrics':
          'ૐ ભૂર્ભુવઃ સ્વઃ તત્સવિતુર્વરેણ્યં ભર્ગો દેવસ્ય ધીમહિ ધિયો યો નઃ પ્રચોદયાત્ ॥',
      'meaning':
          'તે સર્વશક્તિમાન સૂર્યરૂપ પરમાત્માના દિવ્ય તેજનું અમે ધ્યાન ધરીએ છીએ, જે આપણી બુદ્ધિને સત્ય અને પ્રકાશ તરફ દોરે.',
    },
    {
      'id': 'track_3',
      'title': 'ૐ જય જગદીશ હરે - મહા આરતી (Om Jai Jagdish Hare)',
      'hindiTitle': 'ॐ जय जगदीश हरे - दिव्य आरती',
      'englishTitle': 'Om Jai Jagdish Hare - Vishnu Aarti',
      'artist': 'અનુરાધા પૌડવાલ (Anuradha Paudwal)',
      'category': 'Aartis',
      'deity': 'Vishnu',
      'duration': '5:31',
      'durationSeconds': 331,
      'icon': '🪔',
      'audioAsset': 'audio/om_jai_jagdish_hare_aarti.mp3',
      'gradient': [0xFFF43F5E, 0xFFFB7185],
      'sanskrit':
          'ॐ जय जगदीश हरे, स्वामी जय जगदीश हरे ।\nभक्त जनों के संकट, क्षण में दूर करे ॥',
      'gujaratiLyrics':
          'ૐ જય જગદીશ હરે, સ્વામી જય જગદીશ હરે ।\nભક્તજનોના સંકટ, પળમાં દૂર કરે ॥',
      'meaning':
          'હે જગતના પાલનહાર જગદીશ! આપ ભક્તોના સર્વ દુઃખ અને કષ્ટો એક ક્ષણમાં હરી લો છો. આપની નિત્ય જય હો.',
    },
    {
      'id': 'track_4',
      'title': 'શિવ મહામૃત્યુંજય મંત્ર (Shiva Mahamrityunjaya)',
      'hindiTitle': 'शिव महामृत्युंजय मंत्र (११ जाप)',
      'englishTitle': 'Shiva Mahamrityunjaya Mantra - Divine Healing',
      'artist': 'શિવ સ્તોત્ર વૃંદ',
      'category': 'Mantras',
      'deity': 'Shiva',
      'duration': '4:29',
      'durationSeconds': 269,
      'icon': '🔱',
      'audioAsset': 'audio/shiva_mahamrityunjaya_mantra.mp3',
      'gradient': [0xFF2563EB, 0xFF60A5FA],
      'sanskrit':
          'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम् ।\nउर्वारुकमिव बन्धनान्मृत्योर्मुक्षीय मामृतात् ॥',
      'gujaratiLyrics':
          'ૐ ત્ર્યંબકં યજામહે સુગંધિં પુષ્ટિવર્ધનમ્ ।\nઉર્વારુકમિવ બંધનાન્મૃત્યોર્મુક્ષીય મામૃતાત્ ॥',
      'meaning':
          'અમે ત્રિનેત્રધારી સુગંધિત શિવજીની ઉપાસના કરીએ છીએ, જે પોષણ આપનાર છે. જેમ પાકેલું કાકડી વેલાથી મુક્ત થાય તેમ અમને મૃત્યુના ભયથી મુક્ત કરો.',
    },
    {
      'id': 'track_5',
      'title': 'શ્રી હનુમાન ચાલીસા (Shri Hanuman Chalisa)',
      'hindiTitle': 'श्री हनुमान चालीसा',
      'englishTitle': 'Shri Hanuman Chalisa - Powerful Recitation',
      'artist': 'હરિહરન & ગુલશન કુમાર',
      'category': 'Bhajans',
      'deity': 'Hanuman',
      'duration': '10:23',
      'durationSeconds': 623,
      'icon': '🚩',
      'audioAsset': 'audio/hanuman_chalisa.m4a',
      'gradient': [0xFFFF7A00, 0xFFFFC107],
      'sanskrit':
          'श्री गुरु चरन सरोज रज निज मनु मुकुरु सुधारि ।\nबरनऊं रघुबर बिमल जसु जो दायकु फल चारि ॥',
      'gujaratiLyrics':
          'શ્રી ગુરુ ચરન સરોજ રજ નિજ મનુ મુકુરુ સુધારિ ।\nબરનઉં રઘુબર બિમલ જસુ જો દાયકુ ફલ ચારિ ॥',
      'meaning':
          'ગુરુદેવના ચરણકમળની રજથી મનના દર્પણને પવિત્ર કરી, શ્રીરામના નિર્મળ યશનું વર્ણન કરું છું જે ચારેય ફળ આપનાર છે.',
    },
    {
      'id': 'track_6',
      'title': 'હરે કૃષ્ણ મહામંત્ર સંકીર્તન (Hare Krishna Kirtan)',
      'hindiTitle': 'हरे कृष्ण महामंत्र अखंड संकीर्तन',
      'englishTitle': 'Hare Krishna Mahamantra Sankirtan',
      'artist': 'પ્રભુ વિશ્વંભર દાસ (Prabhu Vishwambhar Das)',
      'category': 'Kirtan',
      'deity': 'Krishna',
      'duration': '33:52',
      'durationSeconds': 2032,
      'icon': '🪷',
      'audioAsset': 'audio/hare_krishna_mahamantra.mp3',
      'gradient': [0xFF10B981, 0xFF34D399],
      'sanskrit':
          'हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे ।\nहरे राम हरे राम राम राम हरे हरे ॥',
      'gujaratiLyrics':
          'હરે કૃષ્ણ હરે કૃષ્ણ કૃષ્ણ કૃષ્ણ હરે હરે ।\nહરે રામ હરે રામ રામ રામ હરે હરે ॥',
      'meaning':
          'શ્રીકૃષ્ણ અને શ્રીરામના પરમ પવિત્ર નામોનું અખંડ સ્મરણ, જે આત્માને અનંત શાંતિ અને પરમાનંદ આપે છે.',
    },
    {
      'id': 'track_7',
      'title': 'શ્રી રામચંદ્ર કૃપાલુ ભજુ મન (Ram Stuti)',
      'hindiTitle': 'श्री रामचंद्र कृपालु भजु मन हरण भवभय दारुणम्',
      'englishTitle': 'Shree Ram Chandra Kripalu Bhajman',
      'artist': 'વિક્રાંત શ્રીવાસ્તવ (Vikrant Srivastava)',
      'category': 'Stotras',
      'deity': 'Ram',
      'duration': '4:17',
      'durationSeconds': 257,
      'icon': '🏹',
      'audioAsset': 'audio/shree_ram_chandra_kripalu.aac',
      'gradient': [0xFFFF7A00, 0xFF00B4D8],
      'sanskrit':
          'श्रीरामचन्द्र कृपालु भजु मन हरण भवभय दारुणम् ।\nनव कंज लोचन कंज मुख कर कंज पद कंजारुणम् ॥',
      'gujaratiLyrics':
          'શ્રીરામચંદ્ર કૃપાલુ ભજુ મન હરણ ભવભય દારુણમ્ ।\nનવ કંજ લોચન કંજ મુખ કર કંજ પદ કંજારુણમ્ ॥',
      'meaning':
          'હે મન! કૃપાળુ શ્રીરામચંદ્રજીનું ભજન કર, જે સંસારના મહાન ભયને હરનારા છે.',
    },
  ];

  void _loadLocalDefaults() {
    tracks.assignAll(defaultTracks);
  }

  Future<void> _loadPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favs = prefs.getStringList('favorite_bhajans');
      if (favs != null) {
        favoriteTrackIds.assignAll(favs);
      }
    } catch (_) {}
  }

  // Playback Control Methods
  Future<void> playTrack(
    Map<String, dynamic> track, {
    bool forceRestart = false,
  }) async {
    if (!forceRestart &&
        currentTrack.value?['id'] == track['id'] &&
        isPlaying.value) {
      pauseAudio();
      return;
    }

    _simulatedTimer?.cancel();
    currentTrack.value = track;
    isPlaying.value = true;
    playbackProgress.value = 0.0;
    currentSeconds.value = 0;
    totalDurationSeconds.value = (track['durationSeconds'] as int?) ?? 300;

    final assetPath = track['audioAsset']?.toString() ?? '';
    final url = track['audioUrl']?.toString() ?? '';

    try {
      _isTtsFallbackActive = false;
      _flutterTts?.stop();
      if (assetPath.isNotEmpty) {
        await _audioPlayer?.stop();
        await _audioPlayer?.play(AssetSource(assetPath));
      } else if (url.isNotEmpty && url.startsWith('http')) {
        await _audioPlayer?.stop();
        await _audioPlayer?.play(UrlSource(url));
      } else {
        _playTtsChantFallback(track);
        _startSimulatedProgressIfOffline(totalDurationSeconds.value);
      }
    } catch (e) {
      debugPrint('Audio playback error, falling back to divine chant: $e');
      _playTtsChantFallback(track);
      _startSimulatedProgressIfOffline(totalDurationSeconds.value);
    }
  }

  void _playTtsChantFallback(Map<String, dynamic> track) async {
    _isTtsFallbackActive = true;
    final textToChant =
        (track['sanskrit'] ?? track['gujaratiLyrics'] ?? track['title'] ?? '')
            .toString();
    if (textToChant.isNotEmpty) {
      try {
        await _flutterTts?.speak(textToChant);
      } catch (e) {
        debugPrint('TTS Chant fallback error: $e');
      }
    }
  }

  void _startSimulatedProgressIfOffline(int totalSec) {
    _simulatedTimer?.cancel();
    _simulatedTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!isPlaying.value) return;

      currentSeconds.value++;
      if (totalSec > 0) {
        playbackProgress.value = (currentSeconds.value / totalSec).clamp(
          0.0,
          1.0,
        );
      }

      if (currentSeconds.value >= totalSec) {
        if (isLooping.value) {
          currentSeconds.value = 0;
          playbackProgress.value = 0.0;
          if (_isTtsFallbackActive && currentTrack.value != null) {
            _playTtsChantFallback(currentTrack.value!);
          }
        } else {
          playNext();
        }
      }
    });
  }

  void togglePlayPause() {
    if (currentTrack.value == null && tracks.isNotEmpty) {
      playTrack(tracks.first);
      return;
    }

    if (isPlaying.value) {
      pauseAudio();
    } else {
      resumeAudio();
    }
  }

  void pauseAudio() {
    isPlaying.value = false;
    try {
      _audioPlayer?.pause().catchError((_) {});
      if (_isTtsFallbackActive) {
        _flutterTts?.stop().catchError((_) => null);
      }
    } catch (_) {}
  }

  void resumeAudio() {
    isPlaying.value = true;
    try {
      if (_isTtsFallbackActive && currentTrack.value != null) {
        _playTtsChantFallback(currentTrack.value!);
      } else {
        _audioPlayer?.resume().catchError((_) {
          if (currentTrack.value != null) {
            playTrack(currentTrack.value!);
          }
        });
      }
    } catch (_) {
      if (currentTrack.value != null) {
        playTrack(currentTrack.value!);
      }
    }
  }

  void stopAudio() {
    _simulatedTimer?.cancel();
    isPlaying.value = false;
    playbackProgress.value = 0.0;
    currentSeconds.value = 0;
    currentTrack.value = null;
    try {
      _audioPlayer?.stop().catchError((_) {});
      _flutterTts?.stop().catchError((_) => null);
    } catch (_) {}
  }

  void seekTo(double progress) {
    playbackProgress.value = progress.clamp(0.0, 1.0);
    final totalSec = totalDurationSeconds.value;
    currentSeconds.value = (progress * totalSec).round();
    try {
      _audioPlayer
          ?.seek(Duration(seconds: currentSeconds.value))
          .catchError((_) {});
    } catch (_) {}
  }

  void playNext() {
    if (tracks.isEmpty) return;
    final currentIdx = tracks.indexWhere(
      (t) => t['id'] == currentTrack.value?['id'],
    );
    final nextIdx = (currentIdx + 1) % tracks.length;
    playTrack(tracks[nextIdx]);
  }

  void playPrevious() {
    if (tracks.isEmpty) return;
    final currentIdx = tracks.indexWhere(
      (t) => t['id'] == currentTrack.value?['id'],
    );
    final prevIdx = currentIdx > 0 ? (currentIdx - 1) : (tracks.length - 1);
    playTrack(tracks[prevIdx]);
  }

  void toggleFavorite(String trackId) async {
    if (favoriteTrackIds.contains(trackId)) {
      favoriteTrackIds.remove(trackId);
    } else {
      favoriteTrackIds.add(trackId);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('favorite_bhajans', favoriteTrackIds.toList());
    } catch (_) {}
  }

  bool isFavorite(String trackId) => favoriteTrackIds.contains(trackId);

  String formatSeconds(int totalSec) {
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  List<Map<String, dynamic>> get filteredTracks {
    final cat = categories[activeCategoryIndex.value];
    final q = searchQuery.value.toLowerCase().trim();

    return tracks.where((t) {
      final matchCategory =
          activeCategoryIndex.value == 0 || t['category'] == cat;
      if (!matchCategory) return false;

      if (q.isEmpty) return true;
      final title = (t['title']?.toString() ?? '').toLowerCase();
      final hindiTitle = (t['hindiTitle']?.toString() ?? '').toLowerCase();
      final englishTitle = (t['englishTitle']?.toString() ?? '').toLowerCase();
      final artist = (t['artist']?.toString() ?? '').toLowerCase();
      final deity = (t['deity']?.toString() ?? '').toLowerCase();
      final sanskrit = (t['sanskrit']?.toString() ?? '').toLowerCase();
      final gujarati = (t['gujaratiLyrics']?.toString() ?? '').toLowerCase();
      final meaning = (t['meaning']?.toString() ?? '').toLowerCase();

      return title.contains(q) ||
          hindiTitle.contains(q) ||
          englishTitle.contains(q) ||
          artist.contains(q) ||
          deity.contains(q) ||
          sanskrit.contains(q) ||
          gujarati.contains(q) ||
          meaning.contains(q);
    }).toList();
  }
}
