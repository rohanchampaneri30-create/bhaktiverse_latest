import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/auth_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';

class MeditationView extends StatefulWidget {
  const MeditationView({super.key});

  @override
  State<MeditationView> createState() => _MeditationViewState();
}

class _MeditationViewState extends State<MeditationView> with TickerProviderStateMixin {
  late final AnimationController _breathController;
  late final Animation<double> _scaleAnimation;

  bool _isMeditating = false;
  int _selectedMinutes = 5;
  int _secondsRemaining = 300;
  Timer? _sessionTimer;

  int _selectedTechniqueIndex = 0;
  String _activeSound = 'Flute & Om';

  final List<Map<String, dynamic>> _techniques = [
    {'name': 'Om Resonance', 'sub': 'Chanting Peace', 'cycle': 6},
    {'name': '4-4 Box Breathing', 'sub': 'Sama Vritti', 'cycle': 8},
    {'name': '4-7-8 Deep Calm', 'sub': 'Pranayama', 'cycle': 10},
    {'name': 'Sacred Stillness', 'sub': 'Mindful Dhyana', 'cycle': 5},
  ];

  final List<Map<String, String>> _soundscapes = [
    {'name': 'Flute & Om', 'icon': '🪈', 'desc': 'Divine Bansuri'},
    {'name': 'Temple Bells', 'icon': '🔔', 'desc': 'Sacred Mandir'},
    {'name': 'Ganges River', 'icon': '🌊', 'desc': 'Holy Waters'},
    {'name': 'Singing Bowls', 'icon': '🥣', 'desc': 'Tibetan Chime'},
    {'name': 'Sacred Rain', 'icon': '🌧️', 'desc': 'Gentle Monsoon'},
  ];

  final List<int> _durations = [3, 5, 10, 15, 20];

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.25).animate(
      CurvedAnimation(parent: _breathController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _breathController.dispose();
    super.dispose();
  }

  void _toggleMeditation() {
    setState(() {
      _isMeditating = !_isMeditating;
      if (_isMeditating) {
        _secondsRemaining = _selectedMinutes * 60;
        _breathController.repeat(reverse: true);
        _sessionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
          if (_secondsRemaining > 0) {
            setState(() => _secondsRemaining--);
          } else {
            _endSession();
          }
        });
      } else {
        _endSession();
      }
    });
  }

  void _endSession() {
    _sessionTimer?.cancel();
    _breathController.stop();
    if (_isMeditating) {
      final auth = AuthController.to;
      auth.totalMeditationMinutes.value += _selectedMinutes;
      auth.addKarma(_selectedMinutes * 10, reason: 'Mindful Dhyana Session (${_selectedMinutes}m)');
      try {
        SharedPreferences.getInstance().then((prefs) {
          prefs.setInt('total_meditation_minutes', auth.totalMeditationMinutes.value);
        });
      } catch (_) {}
    }
    setState(() {
      _isMeditating = false;
      _secondsRemaining = _selectedMinutes * 60;
    });

    Get.snackbar(
      '🙏 Session Completed',
      'Peace and divine tranquility surround your soul. +${_selectedMinutes * 10} Karma points earned!',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppTheme.saffronPrimary,
      colorText: Colors.white,
    );

    // Smart Frequency-Capped Interstitial on Meditation End
    AdService.recordActionAndShowInterstitial(interval: 2);
  }

  String _getBreathPrompt() {
    if (!_isMeditating) return 'Breathe In... Be Present';
    final val = _breathController.value;
    if (_breathController.status == AnimationStatus.forward) {
      return val < 0.8 ? 'Breathe In deeply (Prana)...' : 'Hold gently (Kumbhaka)...';
    } else {
      return val > 0.2 ? 'Exhale slowly (Rechaka)...' : 'Rest in stillness (Shunya)...';
    }
  }

  String _formatTimer(int sec) {
    final m = sec ~/ 60;
    final s = sec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        _sessionTimer?.cancel();
        _breathController.stop();
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Mindful Dhyana'),
        actions: [
          IconButton(
            tooltip: 'Meditation Guidance',
            onPressed: () {
              Get.snackbar(
                'Dhyana & Pranayama',
                'Align your mind with rhythmic breathing and divine soundscapes.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: AppTheme.saffronPrimary,
                colorText: Colors.white,
              );
            },
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
        child: Column(
          children: [
            // Guided Breathing Lotus Animation with Multi-Layer Glow
            _buildBreathingOrb(theme, isDark),
            const SizedBox(height: 28),

            // Realtime Prompt & Timer
            AnimatedBuilder(
              animation: _breathController,
              builder: (context, _) {
                return Column(
                  children: [
                    Text(
                      _getBreathPrompt(),
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.3),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isMeditating
                          ? 'Remaining: ${_formatTimer(_secondsRemaining)}'
                          : 'Guided yogic breathwork with ambient frequency',
                      style: TextStyle(
                        color: _isMeditating ? AppTheme.saffronPrimary : theme.colorScheme.onSurfaceVariant,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),

            // Pranayama Technique Selector
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Breathing Technique',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: theme.colorScheme.onSurface),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _techniques.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final t = _techniques[index];
                  final isSelected = _selectedTechniqueIndex == index;
                  return ChoiceChip(
                    label: Text(
                      t['name'] as String,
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
                      color: isSelected ? AppTheme.saffronPrimary : (isDark ? Colors.white12 : Colors.black12),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onSelected: (_) {
                      setState(() {
                        _selectedTechniqueIndex = index;
                        final cycle = _techniques[index]['cycle'] as int;
                        _breathController.duration = Duration(seconds: cycle ~/ 2);
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 22),

            // Session Duration Selector
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Session Duration',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: theme.colorScheme.onSurface),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: _durations.map((m) {
                final isSelected = _selectedMinutes == m;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(
                        '$m min',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: AppTheme.saffronPrimary,
                      backgroundColor: isDark ? const Color(0xFF1B1629) : Colors.white,
                      side: BorderSide(
                        color: isSelected ? AppTheme.saffronPrimary : (isDark ? Colors.white12 : Colors.black12),
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      onSelected: (_) {
                        setState(() {
                          _selectedMinutes = m;
                          _secondsRemaining = m * 60;
                        });
                      },
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),

            // Ambient Soundscapes
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ambient Atmosphere',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: theme.colorScheme.onSurface),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _soundscapes.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final sound = _soundscapes[index];
                  final isSelected = _activeSound == sound['name'];
                  return ChoiceChip(
                    avatar: Text(sound['icon']!, style: const TextStyle(fontSize: 14)),
                    label: Text(
                      sound['name']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppTheme.royalAmethyst,
                    backgroundColor: isDark ? const Color(0xFF1B1629) : Colors.white,
                    side: BorderSide(
                      color: isSelected ? AppTheme.royalAmethyst : (isDark ? Colors.white12 : Colors.black12),
                    ),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    onSelected: (_) {
                      setState(() => _activeSound = sound['name']!);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 32),

            // Start / End Meditation Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton.icon(
                onPressed: _toggleMeditation,
                icon: Icon(_isMeditating ? Icons.stop_circle_rounded : Icons.play_arrow_rounded, size: 24),
                label: Text(
                  _isMeditating ? 'END MEDITATION' : 'BEGIN $_selectedMinutes MIN SESSION',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: _isMeditating ? const Color(0xFFDC2626) : AppTheme.saffronPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildBreathingOrb(ThemeData theme, bool isDark) {
    return Center(
      child: SizedBox(
        width: 250,
        height: 250,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Ambient outer glowing pulse ring
            AnimatedBuilder(
              animation: _breathController,
              builder: (context, _) {
                final scale = 1.0 + (_breathController.value * 0.35);
                return Container(
                  width: 190 * scale,
                  height: 190 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.saffronPrimary.withValues(
                      alpha: 0.18 - (_breathController.value * 0.10),
                    ),
                  ),
                );
              },
            ),

            // Secondary pulse ring
            AnimatedBuilder(
              animation: _breathController,
              builder: (context, _) {
                final scale = 1.0 + (_breathController.value * 0.18);
                return Container(
                  width: 170 * scale,
                  height: 170 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.royalAmethyst.withValues(
                      alpha: 0.22 - (_breathController.value * 0.12),
                    ),
                  ),
                );
              },
            ),

            // Central Sacred Lotus Core
            ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.divineAuraGradient,
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.saffronPrimary.withValues(alpha: 0.4),
                      blurRadius: 36,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: Text('🪷', style: TextStyle(fontSize: 64)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
