import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/auth_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';

class JapaMalaView extends StatefulWidget {
  const JapaMalaView({super.key});

  @override
  State<JapaMalaView> createState() => _JapaMalaViewState();
}

class _JapaMalaViewState extends State<JapaMalaView> with SingleTickerProviderStateMixin {
  // Independent mantra progress tracking
  final Map<int, int> _mantraCounts = {};
  final Map<int, int> _mantraCompletedMalas = {};
  final Map<int, int> _mantraSeconds = {};

  int get _count => _mantraCounts[_selectedMantraIndex] ?? 0;
  set _count(int val) => _mantraCounts[_selectedMantraIndex] = val;

  int get _completedMalas => _mantraCompletedMalas[_selectedMantraIndex] ?? 0;
  set _completedMalas(int val) => _mantraCompletedMalas[_selectedMantraIndex] = val;

  int get _secondsElapsed => _mantraSeconds[_selectedMantraIndex] ?? 0;
  set _secondsElapsed(int val) => _mantraSeconds[_selectedMantraIndex] = val;

  int _selectedMantraIndex = 0;
  int _targetMalas = 1;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  // Session timer
  late Timer _sessionTimer;

  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;

  FlutterTts? _tts;

  final List<Map<String, dynamic>> _mantras = [
    {
      'title': 'Maha Mantra',
      'deity': 'Lord Krishna & Rama',
      'sanskrit': 'हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे।\nहरे राम हरे राम राम राम हरे हरे॥',
      'chantPronounce': 'हरे कृष्ण हरे कृष्ण कृष्ण कृष्ण हरे हरे, हरे राम हरे राम राम राम हरे हरे',
      'transliteration': 'Hare Krishna Hare Krishna Krishna Krishna Hare Hare\nHare Rama Hare Rama Rama Rama Hare Hare',
      'meaning': 'O all-attractive Lord Krishna and source of all pleasure Lord Rama, please engage me in your divine service.',
    },
    {
      'title': 'Shiva Panchakshari',
      'deity': 'Lord Shiva',
      'sanskrit': 'ॐ नमः शिवाय',
      'chantPronounce': 'ॐ नमः शिवाय',
      'transliteration': 'Om Namah Shivaya',
      'meaning': 'I bow to the auspicious supreme consciousness that resides within all beings.',
    },
    {
      'title': 'Gayatri Mantra',
      'deity': 'Mother Savitri / Sun',
      'sanskrit': 'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि ધિયો યો નઃ પ્રચોદયાત્॥',
      'chantPronounce': 'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्',
      'transliteration': 'Om Bhur Bhuvaḥ Svaḥ Tat-savitur Vareṇyaṃ Bhargo Devasya Dhīmahi Dhiyo Naḥ Pracodayāt',
      'meaning': 'May the divine radiant light illuminate our intellect and dispel spiritual ignorance.',
    },
    {
      'title': 'Mahamrityunjaya Mantra',
      'deity': 'Lord Shiva',
      'sanskrit': 'ॐ ત્ર્યમ્બકં યજામહે સુગન્ધિં પુષ્ટિવર્ધનમ્। ઉર્વારુકમિવ બંધનાન્ મૃત્યોર્મુક્ષીય મામૃતાત્॥',
      'chantPronounce': 'ॐ त्र्यम्बकं यजामहे सुगन्धिं पुष्टिवर्धनम्। उर्वारुकमिव बन्धनान् मृत्योर्मुक्षीय मामृतात्',
      'transliteration': 'Om Tryambakaṃ Yajāmahe Sugandhiṃ Puṣṭi-vardhanam Urvārukam Iva Bandhanān Mṛtyor Mukṣīya Māmṛtāt',
      'meaning': 'We worship the three-eyed Lord who nourishes all beings. May He liberate us from mortality into immortality.',
    },
    {
      'title': 'Vasudeva Mantra',
      'deity': 'Lord Vishnu',
      'sanskrit': 'ॐ નમો ભગવતે વાસુદેવાય',
      'chantPronounce': 'ॐ नमो भगवते वासुदेवाय',
      'transliteration': 'Om Namo Bhagavate Vasudevaya',
      'meaning': 'Salutations to the Supreme Lord Vasudeva, the all-pervading divine protector.',
    },
    {
      'title': 'Ganesh Mantra',
      'deity': 'Lord Ganesha',
      'sanskrit': 'ॐ ગં ગણપતયે નમઃ',
      'chantPronounce': 'ॐ गं गणपतये नमः',
      'transliteration': 'Om Gam Ganapataye Namaha',
      'meaning': 'Salutations to Lord Ganesha, the remover of all obstacles and giver of auspicious beginnings.',
    },
    {
      'title': 'Hanuman Mantra',
      'deity': 'Lord Hanuman',
      'sanskrit': 'ॐ હં હનુમતે નમઃ',
      'chantPronounce': 'ॐ हं हनुमते नमः',
      'transliteration': 'Om Hum Hanumate Namaha',
      'meaning': 'Salutations to Lord Hanuman, the embodiment of devotion, immense courage and strength.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _initTtsEngine();
    _loadSavedMantraCounts();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  void _initTtsEngine() {
    try {
      _tts = FlutterTts();
      _tts?.setLanguage("hi-IN").catchError((_) => null);
      _tts?.setPitch(0.95).catchError((_) => null);
      _tts?.setSpeechRate(0.48).catchError((_) => null);
      _tts?.setVolume(1.0).catchError((_) => null);
    } catch (e) {
      debugPrint('Japa TTS init note: $e');
    }
  }

  Future<void> _loadSavedMantraCounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = AuthController.to.firebaseUser.value?.uid ?? 'user';
      for (int i = 0; i < _mantras.length; i++) {
        _mantraCounts[i] = prefs.getInt('japa_count_${uid}_$i') ?? 0;
        _mantraCompletedMalas[i] = prefs.getInt('japa_malas_${uid}_$i') ?? 0;
        _mantraSeconds[i] = prefs.getInt('japa_seconds_${uid}_$i') ?? 0;
      }
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Load japa count note: $e');
    }
  }

  Future<void> _saveMantraProgress(int index) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final uid = AuthController.to.firebaseUser.value?.uid ?? 'user';
      await prefs.setInt('japa_count_${uid}_$index', _mantraCounts[index] ?? 0);
      await prefs.setInt('japa_malas_${uid}_$index', _mantraCompletedMalas[index] ?? 0);
      await prefs.setInt('japa_seconds_${uid}_$index', _mantraSeconds[index] ?? 0);
    } catch (e) {
      debugPrint('Save japa count note: $e');
    }
  }

  @override
  void dispose() {
    _sessionTimer.cancel();
    _pulseController.dispose();
    try {
      _tts?.stop();
    } catch (_) {}
    super.dispose();
  }

  void _onBeadTap() {
    _pulseController.forward().then((_) => _pulseController.reverse());

    // 1. Long and tactile haptic vibration
    if (_vibrationEnabled) {
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(milliseconds: 60), () {
        HapticFeedback.vibrate();
      });
    }

    // 2. Audible sound & voice mantra chanting when Speaker is ON
    if (_soundEnabled) {
      SystemSound.play(SystemSoundType.click).catchError((_) {});
      final activeMantra = _mantras[_selectedMantraIndex];
      final chantText = (activeMantra['chantPronounce'] as String?) ??
          (activeMantra['sanskrit'] as String);
      try {
        _tts?.stop();
        _tts?.speak(chantText).catchError((_) => null);
      } catch (_) {}
    }

    setState(() {
      _count++;
      if (_count >= 108) {
        if (_vibrationEnabled) {
          HapticFeedback.heavyImpact();
          Future.delayed(const Duration(milliseconds: 120), () => HapticFeedback.heavyImpact());
          Future.delayed(const Duration(milliseconds: 260), () => HapticFeedback.vibrate());
        }
        _count = 0;
        _completedMalas++;
        AuthController.to.totalChants.value += 108;
        _showMalaCelebration();
      }
    });

    _saveMantraProgress(_selectedMantraIndex);
  }

  void _showMalaCelebration() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: isDark ? const Color(0xFF1E1730) : Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.saffronGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.saffronPrimary.withValues(alpha: 0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Text('📿', style: TextStyle(fontSize: 40)),
              ),
              const SizedBox(height: 18),
              const Text(
                '🙏 108 Beads Completed!',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'You have completed $_completedMalas Mala${_completedMalas > 1 ? 's' : ''} with devotion. May the divine vibration bring deep peace and bliss.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 14, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),

              // Rewarded Ad Blessing Button
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFFF6D00).withValues(alpha: 0.15),
                    foregroundColor: const Color(0xFFFF6D00),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: () {
                    AdService.showRewarded(
                      onEarnedReward: (reward) {
                        AuthController.to.addKarma(200, reason: 'Japa Rewarded Ad Bonus');
                        Get.snackbar(
                          '📿 Divine Karma Blessed!',
                          'તમને ૨૦૦ સાધના કર્મા પોઈન્ટ્સ મળ્યા છે! (Total: ${AuthController.to.karmaPoints.value})',
                          backgroundColor: const Color(0xFF059669),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      onFailed: () {
                        Get.snackbar(
                          'Ad Loading...',
                          'જાહેરાત લોડ થઈ રહી છે, કૃપા કરીને ફરી પ્રયાસ કરો.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    );
                  },
                  icon: const Icon(Icons.stars_rounded, size: 20),
                  label: const Text('2x Karma Blessing (+200 Points) 🎁', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Get.back(),
                  child: const Text('Continue Next Mala', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int totalSeconds) {
    final m = totalSeconds ~/ 60;
    final s = totalSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeMantra = _mantras[_selectedMantraIndex];

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        _sessionTimer.cancel();
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text('japa_title'.tr),
        actions: [
          IconButton(
            tooltip: _vibrationEnabled ? 'Vibration On' : 'Vibration Off',
            onPressed: () {
              setState(() => _vibrationEnabled = !_vibrationEnabled);
              if (_vibrationEnabled) {
                HapticFeedback.heavyImpact();
              }
              Get.snackbar(
                'Haptic Feedback',
                _vibrationEnabled ? 'Bead haptic vibration enabled' : 'Haptic muted',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 1),
              );
            },
            icon: Icon(_vibrationEnabled ? Icons.vibration_rounded : Icons.smartphone_rounded),
          ),
          IconButton(
            tooltip: _soundEnabled ? 'Mute Sound (Silent Reading)' : 'Enable Voice Chant',
            onPressed: () {
              setState(() {
                _soundEnabled = !_soundEnabled;
                if (!_soundEnabled) {
                  _tts?.stop();
                }
              });
              Get.snackbar(
                'Japa Mode',
                _soundEnabled
                    ? 'chant_audio_on'.tr
                    : 'silent_reading_mode'.tr,
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 2),
              );
            },
            icon: Icon(_soundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded),
          ),
          IconButton(
            tooltip: 'Reset Mala',
            onPressed: () {
              _tts?.stop();
              final currentMantraTitle = _mantras[_selectedMantraIndex]['title'];
              setState(() {
                _count = 0;
                _completedMalas = 0;
                _secondsElapsed = 0;
              });
              _saveMantraProgress(_selectedMantraIndex);
              Get.snackbar(
                'Mala Reset',
                '$currentMantraTitle count reset',
                snackPosition: SnackPosition.BOTTOM,
                duration: const Duration(seconds: 1),
              );
            },
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        child: Column(
          children: [
            // Horizontal Mantra Carousel
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _mantras.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final m = _mantras[index];
                  final isSelected = _selectedMantraIndex == index;
                  final mMalas = _mantraCompletedMalas[index] ?? 0;
                  final mCount = _mantraCounts[index] ?? 0;
                  final labelText = mMalas > 0
                      ? '${m['title']} ($mMalas 📿 $mCount)'
                      : (mCount > 0 ? '${m['title']} ($mCount)' : m['title'] as String);

                  return ChoiceChip(
                    label: Text(
                      labelText,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppTheme.saffronPrimary,
                    backgroundColor: isDark ? const Color(0xFF1B1629) : Colors.white,
                    side: BorderSide(
                      color: isSelected
                          ? AppTheme.saffronPrimary
                          : (isDark ? Colors.white12 : Colors.black12),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    onSelected: (_) {
                      _tts?.stop();
                      setState(() {
                        _selectedMantraIndex = index;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Mode Indicator Bar (Audio Chanting vs Silent Reading)
            InkWell(
              onTap: () {
                setState(() {
                  _soundEnabled = !_soundEnabled;
                  if (!_soundEnabled) {
                    _tts?.stop();
                  }
                });
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: _soundEnabled
                      ? AppTheme.saffronPrimary.withValues(alpha: 0.12)
                      : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05)),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _soundEnabled
                        ? AppTheme.saffronPrimary.withValues(alpha: 0.3)
                        : (isDark ? Colors.white12 : Colors.black12),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _soundEnabled ? Icons.volume_up_rounded : Icons.menu_book_rounded,
                      size: 18,
                      color: _soundEnabled ? AppTheme.saffronPrimary : theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _soundEnabled
                            ? 'chant_audio_on'.tr
                            : 'silent_reading_mode'.tr,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: _soundEnabled ? AppTheme.saffronPrimary : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: _soundEnabled ? AppTheme.saffronPrimary : Colors.grey.shade600,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _soundEnabled ? 'chant_on'.tr : 'silent'.tr,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Active Mantra Card with Sanskrit & Meaning
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1629) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.25)),
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.saffronPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      activeMantra['deity'] as String,
                      style: const TextStyle(
                        color: AppTheme.saffronPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    activeMantra['sanskrit'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      height: 1.4,
                      color: isDark ? Colors.white : const Color(0xFF1C1917),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activeMantra['meaning'] as String,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Authentic 108-Beads Rosary Visualizer & Central Tap Button
            _buildBeadRingVisualizer(theme, isDark),
            const SizedBox(height: 20),

            // Stats row (Session Duration, Speed, Goal)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1629) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
              ),
              child: Row(
                children: [
                  _statItem('session_time'.tr, _formatDuration(_secondsElapsed), Icons.timer_outlined, theme),
                  Container(width: 1, height: 32, color: isDark ? Colors.white12 : Colors.black12),
                  _statItem('chants_total'.tr, '${(_completedMalas * 108) + _count}', Icons.auto_awesome_rounded, theme),
                  Container(width: 1, height: 32, color: isDark ? Colors.white12 : Colors.black12),
                  _statItem('target'.tr, '$_targetMalas Mala', Icons.flag_outlined, theme),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Large Tap-to-Chant Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: _onBeadTap,
                icon: const Icon(Icons.touch_app_rounded, size: 22),
                label: Text(
                  'chant_bead_btn'.tr,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Google AdMob Banner Ad
            const BhaktiBannerAd(),
          ],
        ),
      ),
      ),
    );
  }

  Widget _statItem(String label, String value, IconData icon, ThemeData theme) {
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: AppTheme.saffronPrimary),
              const SizedBox(width: 4),
              Text(
                value,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBeadRingVisualizer(ThemeData theme, bool isDark) {
    const ringSize = 270.0;
    const beadCount = 36; // Visually representative beads on the circular mala

    return SizedBox(
      width: ringSize,
      height: ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer Circular Beads
          ...List.generate(beadCount, (index) {
            final angle = (index / beadCount) * 2 * math.pi - (math.pi / 2);
            final radius = (ringSize / 2) - 16;
            final x = (ringSize / 2) + radius * math.cos(angle) - 6;
            final y = (ringSize / 2) + radius * math.sin(angle) - 6;

            final currentBeadProgress = (_count / 108.0) * beadCount;
            final isChanted = index < currentBeadProgress;
            final isMeru = index == 0;

            Color beadColor;
            if (isMeru) {
              beadColor = AppTheme.goldAccent;
            } else if (isChanted) {
              beadColor = AppTheme.saffronPrimary;
            } else {
              beadColor = isDark ? const Color(0xFF3B2F52) : const Color(0xFFD6C7B2);
            }

            return Positioned(
              left: x,
              top: y,
              child: Container(
                width: isMeru ? 16 : 12,
                height: isMeru ? 16 : 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: beadColor,
                  boxShadow: isChanted
                      ? [
                          BoxShadow(
                            color: AppTheme.saffronPrimary.withValues(alpha: 0.5),
                            blurRadius: 6,
                          )
                        ]
                      : null,
                ),
              ),
            );
          }),

          // Center Interactive Pulsing Orb Tap Pad
          ScaleTransition(
            scale: _pulseAnimation,
            child: GestureDetector(
              onTap: _onBeadTap,
              child: Container(
                width: 175,
                height: 175,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.saffronGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.saffronPrimary.withValues(alpha: 0.45),
                      blurRadius: 36,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$_count',
                      style: const TextStyle(
                        fontSize: 62,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '/ 108 BEADS',
                      style: TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w900,
                        fontSize: 11,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Malas: $_completedMalas',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
