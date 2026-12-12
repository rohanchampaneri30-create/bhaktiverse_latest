import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/gita_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';
import '../../services/gita_data_service.dart';
import 'chapter_detail_view.dart';

class GitaView extends StatefulWidget {
  const GitaView({super.key});

  @override
  State<GitaView> createState() => _GitaViewState();
}

class _GitaViewState extends State<GitaView> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final GitaController _gitaController = GitaController.to;

  String _searchQuery = '';
  int _selectedYogaCategory = 0; // 0: All, 1: Karma, 2: Bhakti, 3: Jnana

  final List<String> _yogaCategories = [
    'All 18 Adhyayas',
    'Karma Yoga (1-6)',
    'Bhakti Yoga (7-12)',
    'Jnana Yoga (13-18)',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _gitaController.stopAudio();
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openVerseReader(Map<String, dynamic> chapter, {int initialVerse = 1, bool startAudio = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final chapterNo = chapter['no'] as int;
    final totalVerses = chapter['verses'] as int;
    final chapterName = chapter['name'] as String;

    _gitaController.selectedChapter.value = chapterNo;
    _gitaController.currentVerseIndex.value = initialVerse;
    _gitaController.saveProgress(chapterNo, initialVerse, chapterName);

    if (startAudio) {
      _gitaController.startAudioFromVerse(chapterNo, initialVerse, totalVersesInChapter: totalVerses);
    }

    // Smart Frequency-Capped Interstitial Ad on Chapter Opening
    AdService.recordActionAndShowInterstitial(interval: 3);

    Get.bottomSheet(
      Obx(() {
        final activeVerseNo = _gitaController.currentVerseIndex.value;
        final currentLang = _gitaController.selectedLanguage.value;
        final isPlaying = _gitaController.isPlaying.value;
        final currentMode = _gitaController.mode.value;

        // Fetch verse data dynamically from controller (Firestore / Local fallback)
        final versesList = _gitaController.getVersesForChapter(chapterNo, totalVersesCount: totalVerses);
        final activeVerseData = versesList.firstWhere(
          (v) => v['verseNo'] == activeVerseNo,
          orElse: () => versesList.first,
        );

        final sanskrit = activeVerseData['sanskrit'] ?? 'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन।\nमा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥';
        final transliteration = activeVerseData['transliteration'] ?? 'karmaṇy evādhikāras te mā phaleṣu kadācana...';
        final gujarati = activeVerseData['gujarati'] ?? 'તમારો માત્ર કર્મ કરવામાં જ અધિકાર છે, તેના ફળ પર કદી નહીં.';
        final hindi = activeVerseData['hindi'] ?? 'तुम्हारा केवल कर्म करने में अधिकार है, उसके फलों में कभी नहीं।';
        final english = activeVerseData['english'] ?? 'You have a right to perform your duty, but not to the fruits of action.';
        final padachhed = activeVerseData['padachhed'] ?? 'કર્મણિ + એવ + અધિકારઃ + તે...';
        final krishnaMessage = activeVerseData['krishnaMessage'] ?? 'ફળની ચિંતા છોડીને શ્રેષ્ઠતમ કર્મ કરો. કર્તવ્ય જ સૌથી મોટી પૂજા છે.';

        String activeTranslation = gujarati;
        if (currentLang == 'hindi') activeTranslation = hindi;
        if (currentLang == 'english') activeTranslation = english;

        final verseKey = 'ch_${chapterNo}_v_$activeVerseNo';
        final isSaved = _gitaController.isBookmarked(verseKey);

        return Container(
          height: MediaQuery.of(context).size.height * 0.92,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF130F20) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              // Top Drag Handle
              const SizedBox(height: 12),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white24 : Colors.black12,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 12),

              // Header Bar with Chapter Info & Language Switcher
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        gradient: AppTheme.saffronGradient,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Adhyay $chapterNo',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            chapterName,
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            chapter['sanskrit'] as String? ?? '',
                            style: const TextStyle(color: AppTheme.saffronPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    // Quick Language Switcher Pill
                    _buildLanguagePill('ગુજરાતી', 'gujarati'),
                    const SizedBox(width: 4),
                    _buildLanguagePill('हिन्दी', 'hindi'),
                    const SizedBox(width: 4),
                    _buildLanguagePill('ENG', 'english'),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Mode Selector (Read | Listen | Sync)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                color: isDark ? const Color(0xFF1B1629) : const Color(0xFFFAF7F2),
                child: Row(
                  children: [
                    _modeButton('📖 વાંચન (Read)', GitaMode.read, currentMode),
                    const SizedBox(width: 8),
                    _modeButton('🎧 શ્રવણ (Listen)', GitaMode.listen, currentMode),
                    const SizedBox(width: 8),
                    _modeButton('🔀 સિન્ક (Sync)', GitaMode.syncBoth, currentMode),
                  ],
                ),
              ),

              // Main Verse Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Verse Number & Quick Actions
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.saffronPrimary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Text('🪷', style: TextStyle(fontSize: 12)),
                                const SizedBox(width: 5),
                                Text(
                                  'Shloka $activeVerseNo of $totalVerses',
                                  style: const TextStyle(
                                    color: AppTheme.saffronPrimary,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: isSaved ? 'Bookmarked' : 'Add Bookmark',
                            onPressed: () => _gitaController.toggleBookmark(verseKey),
                            icon: Icon(
                              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              color: isSaved ? AppTheme.saffronPrimary : null,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Add Reflection Note',
                            onPressed: () => _showAddNoteDialog(verseKey),
                            icon: const Icon(Icons.edit_note_rounded),
                          ),
                          IconButton(
                            tooltip: 'Share Shloka',
                            onPressed: () {
                              Get.snackbar(
                                'Shloka Shared',
                                'Sanskrit Shloka with $currentLang translation copied to share!',
                                snackPosition: SnackPosition.BOTTOM,
                              );
                            },
                            icon: const Icon(Icons.share_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // First 2 Shlokas Free & 24h Pass Gate
                      if (!_gitaController.isVerseAccessible(chapterNo, activeVerseNo)) ...[
                        _buildLockedVerseCard(chapterNo, activeVerseNo, theme, isDark),
                      ] else ...[
                        // Sanskrit Shloka Box
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: isDark
                              ? const LinearGradient(colors: [Color(0xFF241A38), Color(0xFF1A1329)])
                              : const LinearGradient(colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)]),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(
                            color: isPlaying
                                ? AppTheme.saffronPrimary
                                : AppTheme.saffronPrimary.withValues(alpha: 0.3),
                            width: isPlaying ? 2 : 1,
                          ),
                          boxShadow: isPlaying
                              ? [
                                  BoxShadow(
                                    color: AppTheme.saffronPrimary.withValues(alpha: 0.25),
                                    blurRadius: 16,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('॥ श्रीमद्भगवद्गीता ॥', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.saffronPrimary)),
                                if (isPlaying) ...[
                                  const SizedBox(width: 8),
                                  const Text('🔊 Chanting...', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.saffronPrimary)),
                                ],
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              sanskrit,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: _gitaController.fontSize.value + 3,
                                fontWeight: FontWeight.w900,
                                height: 1.5,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Transliteration Box
                      _cardSection(
                        'English Transliteration',
                        transliteration,
                        theme,
                        isDark,
                        italic: true,
                        fontSize: _gitaController.fontSize.value - 2,
                      ),
                      const SizedBox(height: 14),

                      // Word-by-Word Sanskrit Breakdown (શબ્દાર્થ અને પદચ્છેદ)
                      if (activeVerseData['wordMeanings'] != null && (activeVerseData['wordMeanings'] as String).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _cardSection(
                            'શબ્દાર્થ (Word-by-Word Meaning)',
                            activeVerseData['wordMeanings'] as String,
                            theme,
                            isDark,
                            fontSize: _gitaController.fontSize.value - 1,
                            headerColor: AppTheme.tulsiEmerald,
                          ),
                        )
                      else if (padachhed.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _cardSection(
                            'પદચ્છેદ અને વ્યાકરણ (Word-by-Word Breakdown)',
                            padachhed,
                            theme,
                            isDark,
                            fontSize: _gitaController.fontSize.value - 2,
                          ),
                        ),

                      // Multilingual Translation Box
                      _cardSection(
                        'અર્થ અને સરળ ભાવાનુવાદ (${currentLang.toUpperCase()})',
                        activeTranslation,
                        theme,
                        isDark,
                        fontSize: _gitaController.fontSize.value,
                        headerColor: AppTheme.saffronPrimary,
                      ),
                      const SizedBox(height: 14),

                      // Deep Commentary & Tatparya (ગૂઢ તાત્પર્ય અને ભાષ્ય)
                      if (activeVerseData['gujaratiTatparya'] != null && (activeVerseData['gujaratiTatparya'] as String).isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _cardSection(
                            'ગૂઢ તાત્પર્ય અને આધ્યાત્મિક રહસ્યાર્થ (Deep Commentary)',
                            activeVerseData['gujaratiTatparya'] as String,
                            theme,
                            isDark,
                            fontSize: _gitaController.fontSize.value - 1,
                            headerColor: AppTheme.royalAmethyst,
                          ),
                        ),

                      // Krishna's Divine Life Message
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF261E38) : const Color(0xFFFFF8E7),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Row(
                              children: [
                                Text('🪷', style: TextStyle(fontSize: 15)),
                                SizedBox(width: 6),
                                Text(
                                  'શ્રીકૃષ્ણ સંદેશ (Divine Life Application)',
                                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppTheme.saffronPrimary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              krishnaMessage,
                              style: TextStyle(
                                fontSize: _gitaController.fontSize.value - 1,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                                color: isDark ? Colors.white.withValues(alpha: 0.95) : const Color(0xFF422006),
                              ),
                            ),
                          ],
                        ),
                      ),
                      ],
                    ],
                  ),
                ),
              ),

              // Bottom Interactive Audio & Navigation Bar
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B1629) : Colors.white,
                  border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08), blurRadius: 16, offset: const Offset(0, -4)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Audio Progress Bar during playback
                    if (isPlaying) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: _gitaController.audioProgress.value,
                          minHeight: 4,
                          backgroundColor: isDark ? Colors.white12 : Colors.black12,
                          valueColor: const AlwaysStoppedAnimation(AppTheme.saffronPrimary),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: 'Previous Shloka',
                          onPressed: activeVerseNo > 1
                              ? () => _gitaController.prevVerse(totalVerses: totalVerses)
                              : null,
                          icon: const Icon(Icons.skip_previous_rounded),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: isPlaying ? const Color(0xFF7C3AED) : AppTheme.saffronPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              if (!_gitaController.isVerseAccessible(chapterNo, activeVerseNo)) {
                                _showUnlockChapterDialog(chapterNo);
                              } else {
                                _gitaController.togglePlayPause(totalVerses: totalVerses);
                              }
                            },
                            icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 22),
                            label: Text(
                              isPlaying ? 'PAUSE CHANTING' : 'LISTEN TO SHLOKA',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.5),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filledTonal(
                          tooltip: 'Next Shloka',
                          onPressed: activeVerseNo < totalVerses
                              ? () => _gitaController.nextVerse(totalVerses: totalVerses)
                              : null,
                          icon: const Icon(Icons.skip_next_rounded),
                        ),
                        const SizedBox(width: 4),
                        // Speed Switcher
                        TextButton(
                          onPressed: () {
                            final current = _gitaController.playbackSpeed.value;
                            if (current == 1.0) {
                              _gitaController.setPlaybackSpeed(1.25);
                            } else if (current == 1.25) {
                              _gitaController.setPlaybackSpeed(1.5);
                            } else {
                              _gitaController.setPlaybackSpeed(1.0);
                            }
                          },
                          child: Text(
                            '${_gitaController.playbackSpeed.value}x',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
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
      }),
      isScrollControlled: true,
    ).whenComplete(() {
      _gitaController.stopAudio();
    });
  }

  Widget _buildLanguagePill(String label, String langCode) {
    return Obx(() {
      final isSelected = _gitaController.selectedLanguage.value == langCode;
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _gitaController.setLanguage(langCode),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.saffronPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppTheme.saffronPrimary : Colors.grey.withValues(alpha: 0.4)),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: isSelected ? Colors.white : null,
            ),
          ),
        ),
      );
    });
  }

  Widget _modeButton(String title, GitaMode targetMode, GitaMode currentMode) {
    final isSelected = currentMode == targetMode;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => _gitaController.setMode(targetMode),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.saffronPrimary.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSelected ? AppTheme.saffronPrimary : Colors.transparent),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: isSelected ? AppTheme.saffronPrimary : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _cardSection(String title, String content, ThemeData theme, bool isDark, {bool italic = false, double fontSize = 14, Color? headerColor}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1629) : const Color(0xFFF9F6F0),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: headerColor ?? AppTheme.saffronPrimary),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              height: 1.45,
              fontStyle: italic ? FontStyle.italic : FontStyle.normal,
              color: isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF2C2523),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddNoteDialog(String verseKey) {
    final textController = TextEditingController(text: _gitaController.userNotes[verseKey] ?? '');
    Get.defaultDialog(
      title: 'Personal Reflection Note',
      titleStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
      content: Padding(
        padding: const EdgeInsets.all(8.0),
        child: TextField(
          controller: textController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'આ શ્લોકમાંથી તમે શું શીખ્યા તે અહીં લખો...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
      ),
      textConfirm: 'Save Note',
      onConfirm: () {
        _gitaController.saveNote(verseKey, textController.text);
        Get.back();
      },
      buttonColor: AppTheme.saffronPrimary,
      confirmTextColor: Colors.white,
    );
  }

  Widget _buildLockedVerseCard(int chapterNo, int verseNo, ThemeData theme, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF241A38) : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppTheme.saffronPrimary.withValues(alpha: isDark ? 0.2 : 0.1),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.saffronPrimary.withValues(alpha: 0.15),
            ),
            child: const Icon(Icons.lock_rounded, size: 38, color: AppTheme.saffronPrimary),
          ),
          const SizedBox(height: 14),
          Text(
            'શ્લોક $verseNo લૉક છે 🔒',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            'આ અધ્યાયના પ્રથમ ૨ શ્લોક મફત છે. આગળના તમામ શ્લોકો, અર્થ અને ઓડિયો ૨૪ કલાક માટે મફત અનલૉક કરવા ૧ નાનો વિડીયો જુઓ.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF059669).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              '🎁 +૧૦૦ બોનસ કર્મા પોઈન્ટ્સ મળશે',
              style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.saffronPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () => _showUnlockChapterDialog(chapterNo),
              icon: const Icon(Icons.play_circle_fill_rounded, size: 22),
              label: const Text(
                'વિડીયો જુઓ & ૨૪ કલાક અનલૉક કરો 🎁',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showUnlockChapterDialog(int chapterNo, {VoidCallback? onUnlocked}) {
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
                      color: AppTheme.saffronPrimary.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Text('🪷', style: TextStyle(fontSize: 40)),
              ),
              const SizedBox(height: 18),
              const Text(
                'દિવ્ય શ્લોક ૨૪ કલાક પાસ',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'અધ્યાય $chapterNo ના આગળના તમામ શ્લોકો, અર્થ અને સંસ્કૃત ઓડિયો આગામી ૨૪ કલાક માટે મફત અનલૉક કરવા ૧ નાનો વિડીયો જુઓ.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13, height: 1.45),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF059669).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '🎁 +૧૦૦ બોનસ કર્મા પોઈન્ટ્સ મળશે',
                  style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.w800, fontSize: 12),
                ),
              ),
              const SizedBox(height: 20),
              // Option 1: Watch Rewarded Video Ad
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.saffronPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    AdService.showRewarded(
                      onEarnedReward: (reward) async {
                        Get.back();
                        await _gitaController.unlockChapterFor24Hours(chapterNo);
                        await AuthController.to.addKarma(100, reason: 'Gita Ad Reward');
                        Get.snackbar(
                          '🎉 અધ્યાય ૨૪ કલાક માટે અનલૉક!',
                          'તમે હવે આ અધ્યાયના તમામ શ્લોકો અને ઓડિયો ૨૪ કલાક સુધી જોઈ શકો છો. તમને ૧૦૦ કર્મા મળ્યા!',
                          backgroundColor: const Color(0xFF059669),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 4),
                        );
                        onUnlocked?.call();
                      },
                      onFailed: () {
                        Get.snackbar(
                          'Ad Loading...',
                          'જાહેરાત લોડ થઈ રહી છે, કૃપા કરીને થોડીવાર પછી ફરી પ્રયાસ કરો.',
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                    );
                  },
                  icon: const Icon(Icons.play_circle_fill_rounded),
                  label: const Text('વિડીયો જુઓ (+૧૦૦ કર્મા) 🎁', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              ),
              const SizedBox(height: 10),
              // Option 2: Instant Unlock using 500 Karma Points
              SizedBox(
                width: double.infinity,
                child: Obx(() {
                  final myKarma = AuthController.to.karmaPoints.value;
                  final hasEnough = myKarma >= 500;
                  return OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: hasEnough ? AppTheme.goldAccent : Colors.grey.withValues(alpha: 0.4), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      if (hasEnough) {
                        Get.back();
                        final success = await AuthController.to.spendKarma(500, reason: 'Unlock Gita Chapter $chapterNo');
                        if (success) {
                          await _gitaController.unlockChapterFor24Hours(chapterNo);
                          Get.snackbar(
                            '✨ ૫૦૦ કર્મા દ્વારા અનલૉક!',
                            'અધ્યાય $chapterNo ૨૪ કલાક માટે સફળતાપૂર્વક Ad-Free અનલૉક થયો!',
                            backgroundColor: const Color(0xFFD97706),
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                            duration: const Duration(seconds: 4),
                          );
                          onUnlocked?.call();
                        }
                      } else {
                        Get.snackbar(
                          'અપૂરતા કર્મા પોઈન્ટ્સ 🪙',
                          'આ વિકલ્પ માટે ૫૦૦ કર્મા જરૂરી છે (તમારી પાસે: $myKarma). વિડીયો જોઈને અથવા જપમાળા/ક્વિઝ દ્વારા કર્મા મેળવો!',
                          backgroundColor: const Color(0xFFDC2626),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                          duration: const Duration(seconds: 4),
                        );
                      }
                    },
                    icon: const Text('🪙', style: TextStyle(fontSize: 16)),
                    label: Text(
                      '૫૦૦ કર્મા વાપરો (તમારી પાસે: $myKarma)',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                        color: hasEnough ? (isDark ? Colors.amberAccent : const Color(0xFFB45309)) : Colors.grey,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Get.back(),
                child: const Text('પછી અનલૉક કરીશ', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showFirebaseSyncDialog() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1730) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 18),
            const Row(
              children: [
                Text('🔥', style: TextStyle(fontSize: 26)),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Firebase Cloud Firestore Sync', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() => Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _gitaController.isFirebaseConnected.value ? const Color(0xFF059669).withValues(alpha: 0.15) : AppTheme.saffronPrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    _gitaController.isFirebaseConnected.value ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                    color: _gitaController.isFirebaseConnected.value ? const Color(0xFF059669) : AppTheme.saffronPrimary,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _gitaController.firestoreSyncStatus.value,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ],
              ),
            )),
            const SizedBox(height: 16),
            const Text(
              'તમે Firebase Firestore માંથી કોઈપણ અધ્યાયનું નામ, સારાંશ કે શ્લોક બદલશો એટલે એપમાં તરત જ રિયલ-ટાઇમ અપડેટ થઈ જશે.\n\nજો Firestore માં હજી ડેટા ન હોય તો નીચેના બટનથી ૧-ક્લિકમાં તમામ ૧૮ અધ્યાયો અપલોડ કરી શકો છો:',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 18),
            Obx(() {
              final isSeeding = _gitaController.isSeedingToFirebase.value;
              return SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.saffronPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: isSeeding ? null : () => _gitaController.seedAllDataToFirebase(),
                  icon: isSeeding
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.cloud_upload_rounded),
                  label: Text(
                    isSeeding ? 'Uploading 18 Adhyayas...' : 'Seed 18 Adhyayas to Firebase Firestore 🔥',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        _gitaController.stopAudio();
      },
      child: Scaffold(
      appBar: AppBar(
        title: const Text('Shrimad Bhagavad Gita'),
        actions: [
          Obx(() {
            final isSeeding = _gitaController.isSeedingToFirebase.value;
            final isLive = _gitaController.isFirebaseConnected.value;
            return IconButton(
              tooltip: isLive ? 'Firebase Live Synced' : 'Sync to Firebase Firestore',
              onPressed: () => _showFirebaseSyncDialog(),
              icon: isSeeding
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.saffronPrimary))
                  : Icon(
                      isLive ? Icons.cloud_done_rounded : Icons.cloud_sync_rounded,
                      color: isLive ? AppTheme.tulsiEmerald : AppTheme.saffronPrimary,
                    ),
            );
          }),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.saffronPrimary,
          indicatorWeight: 3,
          labelColor: AppTheme.saffronPrimary,
          unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
          labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
          tabs: const [
            Tab(text: '18 Adhyayas 📖'),
            Tab(text: 'Krishna Guidance 🕉️'),
            Tab(text: 'Audio Sanctuary 🎧'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: 18 Adhyayas List with Continue Reading Banner
          _buildChaptersTab(theme, isDark),

          // Tab 2: Krishna Guidance (Gita AI Dilemma Solver)
          _buildKrishnaGuidanceTab(theme, isDark),

          // Tab 3: Continuous Audio Satsang Sanctuary
          _buildAudioSanctuaryTab(theme, isDark),
        ],
      ),
      ),
    );
  }

  Widget _buildChaptersTab(ThemeData theme, bool isDark) {
    return Obx(() {
      final filtered = _gitaController.chapters.where((c) {
        final name = (c['name'] as String? ?? '').toLowerCase();
        final sanskrit = (c['sanskrit'] as String? ?? '').toLowerCase();
        final guj = (c['gujaratiName'] as String? ?? '').toLowerCase();
        final no = c['no'] as int? ?? 1;
        final q = _searchQuery.toLowerCase();

        final matchesQuery = q.isEmpty || name.contains(q) || sanskrit.contains(q) || guj.contains(q) || no.toString() == q;
        if (!matchesQuery) return false;

        if (_selectedYogaCategory == 1) return no >= 1 && no <= 6;
        if (_selectedYogaCategory == 2) return no >= 7 && no <= 12;
        if (_selectedYogaCategory == 3) return no >= 13 && no <= 18;
        return true;
      }).toList();

      return Column(
        children: [
          // Continue Reading Banner (Half Read, Half Listen Handler)
          _buildContinueReadingCard(theme, isDark),

          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search 18 Adhyayas (નામ, શ્લોક કે સંસ્કૃત)...',
                prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.saffronPrimary),
                filled: true,
                fillColor: isDark ? const Color(0xFF1B1629) : Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
              ),
            ),
          ),

          // Category Filter
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: _yogaCategories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final isSelected = _selectedYogaCategory == index;
                return ChoiceChip(
                  label: Text(_yogaCategories[index]),
                  selected: isSelected,
                  onSelected: (val) => setState(() => _selectedYogaCategory = index),
                  selectedColor: AppTheme.saffronPrimary.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: isSelected ? AppTheme.saffronPrimary : theme.colorScheme.onSurfaceVariant,
                    fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                    fontSize: 12,
                  ),
                  side: BorderSide(color: isSelected ? AppTheme.saffronPrimary : Colors.transparent),
                );
              },
            ),
          ),

          // Chapter Cards List
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 30),
              itemCount: filtered.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final c = filtered[index];
                final no = c['no'] as int? ?? (index + 1);
                final name = c['name'] as String? ?? '';
                final sanskrit = c['sanskrit'] as String? ?? '';
                final currentLang = _gitaController.selectedLanguage.value;

                String displayName = c['gujaratiName'] as String? ?? name;
                String displaySummary = c['gujaratiSummary'] as String? ?? '';
                if (currentLang == 'hindi') {
                  displayName = c['hindiName'] as String? ?? name;
                  displaySummary = c['hindiSummary'] as String? ?? displaySummary;
                } else if (currentLang == 'english') {
                  displayName = name;
                  displaySummary = c['summary'] as String? ?? displaySummary;
                }

                return Material(
                  color: isDark ? const Color(0xFF1B1629) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Get.to(() => ChapterDetailView(chapter: c)),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  gradient: AppTheme.saffronGradient,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Center(
                                  child: Text('$no', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(displayName, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                                    const SizedBox(height: 2),
                                    Text(
                                      '$name • $sanskrit',
                                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12, fontWeight: FontWeight.w600),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Open Chapter Shlokas',
                                onPressed: () => Get.to(() => ChapterDetailView(chapter: c)),
                                icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.saffronPrimary, size: 18),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            displaySummary,
                            style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          // Google AdMob Banner
          const BhaktiBannerAd(),
        ],
      );
    });
  }

  Widget _buildContinueReadingCard(ThemeData theme, bool isDark) {
    return Obx(() {
      final ch = _gitaController.lastReadChapter.value;
      final v = _gitaController.lastReadVerse.value;

      return Container(
        margin: const EdgeInsets.fromLTRB(18, 8, 18, 6),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          gradient: AppTheme.saffronGradient,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppTheme.saffronPrimary.withValues(alpha: 0.3),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            const Text('🔖', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('CONTINUE YOUR JOURNEY', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900, fontSize: 10, letterSpacing: 0.8)),
                  const SizedBox(height: 2),
                  Text('Adhyay $ch • Shloka $v', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
                ],
              ),
            ),
            FilledButton.tonal(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFD9480F),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () {
                final targetChapter = _gitaController.chapters.firstWhere(
                  (c) => c['no'] == ch,
                  orElse: () => _gitaController.chapters.isNotEmpty ? _gitaController.chapters.first : GitaDataService.chapters.first,
                );
                Get.to(() => ChapterDetailView(chapter: targetChapter, initialVerse: v));
              },
              child: const Text('Continue 📖', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildKrishnaGuidanceTab(ThemeData theme, bool isDark) {
    return Obx(() {
      final dilemmas = _gitaController.dilemmas;
      return ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppTheme.divineAuraGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              children: [
                Text('🕉️', style: TextStyle(fontSize: 32)),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('શ્રીકૃષ્ણ જીવન માર્ગદર્શન', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
                      SizedBox(height: 3),
                      Text('જીવનની પરિસ્થિતિ પસંદ કરો અને ગીતામાંથી સીધો ઉકેલ મેળવો.', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...dilemmas.map((d) {
            final color = Color(d['color'] as int? ?? 0xFFFF6D00);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: isDark ? const Color(0xFF1B1629) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => _showGuidanceDetail(d),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: color.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(d['icon'] as String? ?? '🪷', style: const TextStyle(fontSize: 22)),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d['mood'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                              const SizedBox(height: 2),
                              Text('Adhyay ${d['chapter']}, Shloka ${d['verse']}', style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w800)),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      );
    });
  }

  void _showGuidanceDetail(Map<String, dynamic> dilemma) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1730) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(2))),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Text(dilemma['icon'] as String? ?? '🪷', style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(dilemma['mood'] as String? ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Shloka
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(colors: [Color(0xFF261D3B), Color(0xFF1A1329)])
                      : const LinearGradient(colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)]),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.3)),
                ),
                child: Text(
                  dilemma['shloka'] as String? ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, height: 1.4),
                ),
              ),
              const SizedBox(height: 14),
              () {
                final currentLang = _gitaController.selectedLanguage.value;
                String guidanceHeader = '✨ શ્રીકૃષ્ણનો દિવ્ય ઉકેલ (Divine Guidance):';
                if (currentLang == 'hindi') {
                  guidanceHeader = '✨ श्रीकृष्ण का दिव्य समाधान (Divine Guidance):';
                } else if (currentLang == 'english') {
                  guidanceHeader = '✨ Lord Krishna\'s Divine Solution (Guidance):';
                }

                return Text(
                  guidanceHeader,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppTheme.saffronPrimary),
                );
              }(),
              const SizedBox(height: 6),
              Text(
                () {
                  final currentLang = _gitaController.selectedLanguage.value;
                  if (currentLang == 'hindi') return dilemma['hindiGuidance'] as String? ?? dilemma['gujaratiGuidance'] as String? ?? '';
                  if (currentLang == 'english') return dilemma['englishGuidance'] as String? ?? dilemma['gujaratiGuidance'] as String? ?? '';
                  return dilemma['gujaratiGuidance'] as String? ?? '';
                }(),
                style: const TextStyle(fontSize: 14, height: 1.45, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Get.back(),
                  child: const Text('સમજાયું 🙏 (Understood)'),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  Widget _buildAudioSanctuaryTab(ThemeData theme, bool isDark) {
    return Obx(() {
      final chapters = _gitaController.chapters;
      return ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppTheme.saffronGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('🎧 સંપૂર્ણ ૧૮ અધ્યાય ઓડિયો સત્સંગ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
                SizedBox(height: 4),
                Text('શુદ્ધ વૈદિક સંસ્કૃત ઉચ્ચારણ અને ગુજરાતી ભાવાનુવાદ સાથે શ્રવણ કરો.', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ...chapters.map((ch) {
            final no = ch['no'] as int? ?? 1;
            final name = ch['name'] as String? ?? '';
            final guj = ch['gujaratiName'] as String? ?? name;
            final verses = ch['verses'] as int? ?? 47;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: isDark ? const Color(0xFF1B1629) : Colors.white,
                borderRadius: BorderRadius.circular(18),
                child: ListTile(
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: AppTheme.divineAuraGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(child: Text('$no', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900))),
                  ),
                  title: Text(guj, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  subtitle: Text('$name • $verses Shlokas', style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12)),
                  trailing: IconButton(
                    onPressed: () => _openVerseReader(ch, startAudio: true),
                    icon: const Icon(Icons.play_circle_fill_rounded, color: AppTheme.saffronPrimary, size: 34),
                  ),
                ),
              ),
            );
          }),
        ],
      );
    });
  }
}
