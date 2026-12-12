import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/devotional_audio_controller.dart';
import '../../controllers/gita_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/divine_animated_bottom_nav.dart';
import '../../routes/app_routes.dart';
import '../gita/gita_view.dart';
import '../japa/japa_view.dart';
import '../music/music_view.dart';
import '../profile/profile_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final GitaController _gitaController = GitaController.to;

  int _selectedNav = 0;
  bool _isBookmarked = false;
  int _quickChantCount = 18;
  bool _isPlayingShloka = false;
  DateTime? _lastBackPressTime;

  final Map<String, bool> _sadhanaTasks = {
    'Morning Japa (108 Chants)': true,
    'Read 1 Gita Verse': true,
    '5-Min Mindful Dhyana': false,
    'Evening Sandhya Aarti': false,
  };

  @override
  void initState() {
    super.initState();
    _loadHomePreferences();
    AdService.loadInterstitial();
    AdService.loadRewarded();
  }

  Future<void> _loadHomePreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _quickChantCount = prefs.getInt('home_quick_chant_count') ?? 18;
        for (final key in _sadhanaTasks.keys) {
          _sadhanaTasks[key] = prefs.getBool('sadhana_task_$key') ?? _sadhanaTasks[key]!;
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    if (_isPlayingShloka) {
      _gitaController.stopAudio();
    }
    DevotionalAudioController.to.stopAudio();
    super.dispose();
  }

  String _getTimeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'greeting_morning'.tr;
    if (hour < 17) return 'greeting_afternoon'.tr;
    return 'greeting_evening'.tr;
  }

  void _navigate(int index) {
    if (_isPlayingShloka) {
      _gitaController.stopAudio();
      setState(() => _isPlayingShloka = false);
    }
    // Always stop Gita audio when leaving Gita tab
    if (index != 1) {
      _gitaController.stopAudio();
    }
    // Always stop Devotional Bhajan audio when leaving Music tab
    if (index != 3) {
      DevotionalAudioController.to.stopAudio();
    }
    if (_selectedNav != index) {
      setState(() => _selectedNav = index);
    }
  }

  void _toggleLanguage() {
    final currentLang = AuthController.to.preferredLanguage.value;
    if (currentLang.contains('Gujarati') || currentLang.contains('ગુજરાતી')) {
      AuthController.to.updateLanguage('हिन्दी');
    } else if (currentLang.contains('Hindi') ||
        currentLang.contains('हिन्दी')) {
      AuthController.to.updateLanguage('English');
    } else {
      AuthController.to.updateLanguage('ગુજરાતી');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        // Stop any running audios on back press
        DevotionalAudioController.to.stopAudio();
        _gitaController.stopAudio();

        if (_selectedNav != 0) {
          setState(() => _selectedNav = 0);
          return;
        }
        final now = DateTime.now();
        if (_lastBackPressTime == null ||
            now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
          _lastBackPressTime = now;
          Get.snackbar(
            'exit_title'.tr,
            'exit_msg'.tr,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFF1E1730),
            colorText: Colors.white,
          );
        } else {
          DevotionalAudioController.to.stopAudio();
          _gitaController.stopAudio();
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        appBar: _selectedNav == 0
            ? AppBar(
                titleSpacing: 18,
                title: Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.saffronPrimary.withValues(alpha: 0.35),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/app_logo.png',
                          width: 36,
                          height: 36,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'app_name'.tr,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                        Text(
                          'app_subtitle'.tr,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                actions: [
                  // Dynamic Language Switcher Chip
                  Obx(() {
                    final currentLang = AuthController.to.preferredLanguage.value;
                    String label = 'ગુજરાતી';
                    if (currentLang.contains('Hindi') ||
                        currentLang.contains('हिन्दी')) {
                      label = 'हिन्दी';
                    } else if (currentLang.contains('English')) {
                      label = 'ENG';
                    } else {
                      label = 'ગુજરાતી';
                    }

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: ActionChip(
                        visualDensity: VisualDensity.compact,
                        backgroundColor: isDark
                            ? const Color(0xFF231C36)
                            : const Color(0xFFFFEDD5),
                        side: BorderSide(
                          color: AppTheme.saffronPrimary.withValues(alpha: 0.4),
                        ),
                        label: Text(
                          label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 11,
                            color: AppTheme.saffronPrimary,
                          ),
                        ),
                        onPressed: _toggleLanguage,
                      ),
                    );
                  }),
                  IconButton(
                    tooltip: 'Toggle Theme',
                    onPressed: () {
                      final newMode = isDark ? ThemeMode.light : ThemeMode.dark;
                      AuthController.to.updateThemeMode(newMode);
                    },
                    icon: Icon(
                      isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              )
            : null,
        bottomNavigationBar: Obx(() {
          final _ = AuthController.to.preferredLanguage.value;
          return DivineAnimatedBottomNav(
            selectedIndex: _selectedNav,
            onItemSelected: _navigate,
            items: [
              DivineNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'nav_home'.tr,
              ),
              DivineNavItem(
                icon: Icons.auto_stories_outlined,
                activeIcon: Icons.auto_stories_rounded,
                label: 'nav_gita'.tr,
              ),
              DivineNavItem(
                icon: Icons.flare_outlined,
                activeIcon: Icons.flare_rounded,
                label: 'nav_japa'.tr,
              ),
              DivineNavItem(
                icon: Icons.music_note_outlined,
                activeIcon: Icons.music_note_rounded,
                label: 'nav_bhajans'.tr,
              ),
              DivineNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'nav_profile'.tr,
              ),
            ],
          );
        }),
        body: IndexedStack(
          index: _selectedNav,
          children: [
            _buildHomeFeed(theme, isDark),
            const GitaView(),
            const JapaMalaView(),
            const MusicView(),
            const ProfileView(),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeFeed(ThemeData theme, bool isDark) {
    return Obx(() {
      final _ = AuthController.to.preferredLanguage.value;
      return SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Devotee Greeting & Streak Banner
            _buildGreetingHeader(theme, isDark),
            const SizedBox(height: 18),

            // Continue Reading / Listening Handler (Seamless Sync)
          _buildContinueGitaCard(theme, isDark),
          const SizedBox(height: 18),

          // Hero Illuminated Shloka of the Day
          _buildShlokaHeroCard(theme, isDark),
          const SizedBox(height: 24),

              // Krishna Guidance Quick Carousel (R&D Feature)
              _buildKrishnaGuidanceSection(theme, isDark),
              const SizedBox(height: 24),

              // Quick Actions Spiritual Hub (6 Features)
              _buildSectionHeader(
                theme,
                'spiritual_hub'.tr,
                'spiritual_hub_sub'.tr,
                Icons.stars_rounded,
              ),
              const SizedBox(height: 12),
              _buildSpiritualHubGrid(theme, isDark),
              const SizedBox(height: 24),

              // Live Quick-Chant Japa Mala Mini Widget
              _buildQuickChantWidget(theme, isDark),
              const SizedBox(height: 24),

              // Daily Sadhana Tracker Checklist
              _buildSadhanaTracker(theme, isDark),
              const SizedBox(height: 20),

              // Google AdMob Test Banner Ad
              const BhaktiBannerAd(),
              const SizedBox(height: 20),

              // Vedic Panchang & Tithi Summary Card
              _buildPanchangCard(theme, isDark),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGreetingHeader(ThemeData theme, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getTimeGreeting(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'greeting_sub'.tr,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.saffronPrimary.withValues(alpha: 0.15),
                AppTheme.goldAccent.withValues(alpha: 0.25),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.saffronPrimary.withValues(alpha: 0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🔥', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(() => Text(
                    '${AuthController.to.streakDays.value} DAYS',
                    style: const TextStyle(
                      color: AppTheme.saffronPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  )),
                  Text(
                    'streak_text'.tr,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContinueGitaCard(ThemeData theme, bool isDark) {
    return Obx(() {
      final ch = _gitaController.lastReadChapter.value;
      final v = _gitaController.lastReadVerse.value;

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B1629) : Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppTheme.saffronPrimary.withValues(alpha: 0.25),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppTheme.saffronGradient,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text('📖', style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'continue_title'.tr,
                    style: const TextStyle(
                      color: AppTheme.saffronPrimary,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Adhyay $ch • Verse $v',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'continue_sub'.tr,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: AppTheme.saffronPrimary,
              ),
              onPressed: () => _navigate(1),
              icon: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 24,
              ),
              tooltip: 'Continue Reading & Audio',
            ),
          ],
        ),
      );
    });
  }

  Widget _buildShlokaHeroCard(ThemeData theme, bool isDark) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF5722), Color(0xFFFF9100), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.saffronPrimary.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -15,
            bottom: -15,
            child: Opacity(
              opacity: 0.12,
              child: const Text(
                'ॐ',
                style: TextStyle(
                  fontSize: 160,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('✨', style: TextStyle(fontSize: 12)),
                          const SizedBox(width: 5),
                          Text(
                            'daily_shloka'.tr,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        setState(() => _isBookmarked = !_isBookmarked);
                        Get.snackbar(
                          'Shloka Bookmarked',
                          _isBookmarked
                              ? 'Added to your sacred bookmarks list'
                              : 'Removed from bookmarks',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: AppTheme.saffronPrimary,
                          colorText: Colors.white,
                          duration: const Duration(seconds: 2),
                        );
                      },
                      icon: Icon(
                        _isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () {
                        Clipboard.setData(const ClipboardData(
                          text: 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥\n\n“તમારો માત્ર કર્મ કરવાનો અધિકાર છે, ફળ પર કદી નહીં.” - BhaktiVerse',
                        ));
                        Get.snackbar(
                          'Divine Shloka Shared',
                          'Verse copied to clipboard for sharing with devotees 🙏',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: const Color(0xFF1E1730),
                          colorText: Colors.white,
                        );
                      },
                      icon: const Icon(
                        Icons.share_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'कर्मण्येवाधिकारस्ते मा फલેषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    height: 1.4,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  final currentLang = AuthController.to.preferredLanguage.value;
                  String translation =
                      '“તમારો માત્ર કર્મ કરવાનો અધિકાર છે, ફળ પર કદી નહીં. ફળની ચિંતા છોડીને શ્રેષ્ઠ કર્મ કરો.”';
                  if (currentLang.contains('Hindi') ||
                      currentLang.contains('हिन्दी')) {
                    translation = '“तुम्हारा अधिकार केवल कर्म करने में है, उसके फलों में कभी नहीं। कर्म फल की चिंता किए बिना उत्तम कर्म करो।”';
                  } else if (currentLang.contains('English')) {
                    translation = '“You have a right to perform your prescribed duty, but you are not entitled to the fruits of action.”';
                  }

                  return Text(
                    translation,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
                  );
                }),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Adhyay 2 • Verse 47',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Spacer(),
                    FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFFD9480F),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        visualDensity: VisualDensity.compact,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        setState(() => _isPlayingShloka = !_isPlayingShloka);
                        if (_isPlayingShloka) {
                          _gitaController.startAudioFromVerse(2, 47);
                        } else {
                          _gitaController.stopAudio();
                        }
                        Get.snackbar(
                          _isPlayingShloka
                              ? 'chanting_audio'.tr
                              : 'Audio Paused',
                          _isPlayingShloka
                              ? 'Playing divine Sanskrit chant audio...'
                              : 'Chant paused',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: const Color(0xFF1E1730),
                          colorText: Colors.white,
                          duration: const Duration(seconds: 2),
                        );
                      },
                      icon: Icon(
                        _isPlayingShloka
                            ? Icons.pause_rounded
                            : Icons.volume_up_rounded,
                        size: 16,
                      ),
                      label: Text(
                        _isPlayingShloka
                            ? 'chanting_audio'.tr
                            : 'listen_audio'.tr,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKrishnaGuidanceSection(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          theme,
          'gita_guidance'.tr,
          'gita_guidance_sub'.tr,
          Icons.psychology_alt_rounded,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 115,
          child: Obx(() {
            final dilemmas = GitaController.to.dilemmas;
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dilemmas.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final d = dilemmas[index];
                final color = d['color'] is int
                    ? Color(d['color'] as int)
                    : Color(
                        int.tryParse(d['color']?.toString() ?? '0xFFFF6D00') ??
                            0xFFFF6D00,
                      );
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () => Get.toNamed(AppRoutes.gita),
                  child: Container(
                    width: 180,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B1629) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: color.withValues(alpha: 0.25)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Text(
                              d['icon'] as String,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const Spacer(),
                            Text(
                              'Adhyay ${d['chapter']}',
                              style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          d['mood'] as String,
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    ThemeData theme,
    String title,
    String subtitle,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.saffronPrimary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.3,
            ),
          ),
        ),
        Expanded(
          child: Text(
            subtitle,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpiritualHubGrid(ThemeData theme, bool isDark) {
    final items = [
      {
        'title': 'hub_gita_18'.tr,
        'sub': 'hub_gita_sub'.tr,
        'icon': Icons.menu_book_rounded,
        'color': const Color(0xFFD97706),
        'route': AppRoutes.gita,
      },
      {
        'title': 'hub_japa'.tr,
        'sub': 'hub_japa_sub'.tr,
        'icon': Icons.radio_button_checked_rounded,
        'color': const Color(0xFF7C3AED),
        'route': AppRoutes.japa,
      },
      {
        'title': 'hub_music'.tr,
        'sub': 'hub_music_sub'.tr,
        'icon': Icons.music_note_rounded,
        'color': const Color(0xFFE11D48),
        'route': AppRoutes.music,
      },
      {
        'title': 'hub_meditation'.tr,
        'sub': 'hub_meditation_sub'.tr,
        'icon': Icons.self_improvement_rounded,
        'color': const Color(0xFF059669),
        'route': AppRoutes.meditation,
      },
      {
        'title': 'hub_quiz'.tr,
        'sub': 'hub_quiz_sub'.tr,
        'icon': Icons.quiz_rounded,
        'color': const Color(0xFF2563EB),
        'route': AppRoutes.quiz,
      },
    ];

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.95,
      ),
      itemBuilder: (context, index) {
        final item = items[index];
        final itemColor = item['color'] as Color;
        return Material(
          color: isDark ? const Color(0xFF1B1629) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () {
              final route = item['route'] as String;
              if (route == AppRoutes.gita) {
                _navigate(1);
              } else if (route == AppRoutes.japa) {
                _navigate(2);
              } else if (route == AppRoutes.music) {
                _navigate(3);
              } else if (route == AppRoutes.profile) {
                _navigate(4);
              } else {
                Get.toNamed(route);
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: itemColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      item['icon'] as IconData,
                      color: itemColor,
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item['title'] as String,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item['sub'] as String,
                    style: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuickChantWidget(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1629) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.saffronPrimary.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              setState(() {
                _quickChantCount = (_quickChantCount + 1) % 109;
                if (_quickChantCount == 108) {
                  Get.snackbar(
                    '🙏 Mala Completed!',
                    'You completed 108 chants on the Home Counter!',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppTheme.goldAccent,
                    colorText: Colors.black,
                  );
                }
              });
              try {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt('home_quick_chant_count', _quickChantCount);
              } catch (_) {}
            },
            child: Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.saffronGradient,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.saffronPrimary.withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$_quickChantCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 18,
                        height: 1,
                      ),
                    ),
                    const Text(
                      'CHANT',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 8,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'quick_japa_title'.tr,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Text(
                      '$_quickChantCount / 108',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.saffronPrimary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: _quickChantCount / 108,
                    backgroundColor: isDark ? Colors.white10 : Colors.black12,
                    valueColor: const AlwaysStoppedAnimation(
                      AppTheme.saffronPrimary,
                    ),
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'quick_japa_sub'.tr,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => Get.toNamed(AppRoutes.japa),
            icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
            tooltip: 'Open Full Japa Mala',
          ),
        ],
      ),
    );
  }

  Widget _buildSadhanaTracker(ThemeData theme, bool isDark) {
    final completedCount = _sadhanaTasks.values.where((v) => v).length;
    final totalCount = _sadhanaTasks.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1629) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🪔', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                'sadhana_checklist'.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.tulsiEmerald.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$completedCount / $totalCount Done',
                  style: const TextStyle(
                    color: AppTheme.tulsiEmerald,
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._sadhanaTasks.entries.map((entry) {
            String taskLabel = entry.key;
            if (entry.key == 'Morning Japa (108 Chants)')
              taskLabel = 'task_morning_japa'.tr;
            if (entry.key == 'Read 1 Gita Verse')
              taskLabel = 'task_read_gita'.tr;
            if (entry.key == '5-Min Mindful Dhyana')
              taskLabel = 'task_dhyana'.tr;
            if (entry.key == 'Evening Sandhya Aarti')
              taskLabel = 'task_evening_aarti'.tr;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () async {
                  setState(() {
                    _sadhanaTasks[entry.key] = !entry.value;
                  });
                  try {
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setBool('sadhana_task_${entry.key}', _sadhanaTasks[entry.key]!);
                  } catch (_) {}
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        entry.value
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: entry.value
                            ? AppTheme.tulsiEmerald
                            : theme.colorScheme.outline,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          taskLabel,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            decoration: entry.value
                                ? TextDecoration.lineThrough
                                : null,
                            color: entry.value
                                ? theme.colorScheme.onSurfaceVariant
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPanchangCard(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF261D3B), const Color(0xFF1A1329)]
              : [const Color(0xFFFFF8E7), const Color(0xFFFFF0D4)],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('🕉️', style: TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(
                'panchang_title'.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.goldAccent.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Shukla Paksha',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _panchangDetail('Tithi', 'Ekadashi', theme),
              _panchangDetail('Nakshatra', 'Rohini', theme),
              _panchangDetail('Yoga', 'Shubha', theme),
              _panchangDetail('Abhijit', '11:45 AM', theme),
            ],
          ),
        ],
      ),
    );
  }

  Widget _panchangDetail(String label, String value, ThemeData theme) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}
