import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/gita_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';

class ChapterDetailView extends StatefulWidget {
  final Map<String, dynamic> chapter;
  final int initialVerse;

  const ChapterDetailView({
    super.key,
    required this.chapter,
    this.initialVerse = 1,
  });

  @override
  State<ChapterDetailView> createState() => _ChapterDetailViewState();
}

class _ChapterDetailViewState extends State<ChapterDetailView> {
  final GitaController _gitaController = GitaController.to;
  final TextEditingController _searchController = TextEditingController();
  String _verseSearchQuery = '';

  int get _chapterNo => widget.chapter['no'] as int? ?? 1;
  int get _totalVerses => widget.chapter['verses'] as int? ?? 47;
  String get _chapterName => widget.chapter['name'] as String? ?? 'Arjuna Vishada Yoga';
  String get _gujaratiName => widget.chapter['gujaratiName'] as String? ?? _chapterName;
  String get _hindiName => widget.chapter['hindiName'] as String? ?? _chapterName;
  String get _sanskritName => widget.chapter['sanskrit'] as String? ?? '';
  String get _summary => widget.chapter['summary'] as String? ?? '';
  String get _gujaratiSummary => widget.chapter['gujaratiSummary'] as String? ?? _summary;
  String get _hindiSummary => widget.chapter['hindiSummary'] as String? ?? _gujaratiSummary;

  String _getChapterTitle(String lang) {
    if (lang == 'hindi') return _hindiName;
    if (lang == 'english') return _chapterName;
    return _gujaratiName;
  }

  String _getChapterSummary(String lang) {
    if (lang == 'hindi') return _hindiSummary;
    if (lang == 'english') return _summary;
    return _gujaratiSummary;
  }

  @override
  void initState() {
    super.initState();
    _gitaController.selectedChapter.value = _chapterNo;
    _gitaController.currentVerseIndex.value = widget.initialVerse;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _gitaController.stopAudio();
    super.dispose();
  }

  void _openFullVerseDetail(int verseNo, {bool startAudio = false}) {
    _gitaController.selectedChapter.value = _chapterNo;
    _gitaController.currentVerseIndex.value = verseNo;
    _gitaController.saveProgress(_chapterNo, verseNo, _chapterName);

    if (startAudio) {
      if (!_gitaController.isVerseAccessible(_chapterNo, verseNo)) {
        _showUnlockDialog();
        return;
      }
      _gitaController.startAudioFromVerse(_chapterNo, verseNo, totalVersesInChapter: _totalVerses);
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Get.bottomSheet(
      Obx(() {
        final activeVerseNo = _gitaController.currentVerseIndex.value;
        final currentLang = _gitaController.selectedLanguage.value;
        final isPlaying = _gitaController.isPlaying.value;
        final isLooping = _gitaController.isLooping.value;
        final isAccessible = _gitaController.isVerseAccessible(_chapterNo, activeVerseNo);

        final versesList = _gitaController.getVersesForChapter(_chapterNo, totalVersesCount: _totalVerses);
        final activeVerseData = versesList.firstWhere(
          (v) => v['verseNo'] == activeVerseNo,
          orElse: () => versesList.first,
        );

        final sanskrit = activeVerseData['sanskrit'] ?? '';
        final transliteration = activeVerseData['transliteration'] ?? '';
        final gujarati = activeVerseData['gujarati'] ?? '';
        final hindi = activeVerseData['hindi'] ?? '';
        final english = activeVerseData['english'] ?? '';
        final padachhed = activeVerseData['padachhed'] ?? '';
        final krishnaMessage = activeVerseData['krishnaMessage'] ?? '';

        String activeTranslation = gujarati;
        if (currentLang == 'hindi') activeTranslation = hindi.isNotEmpty ? hindi : gujarati;
        if (currentLang == 'english') activeTranslation = english.isNotEmpty ? english : gujarati;

        String activeTatparya = activeVerseData['gujaratiTatparya'] ?? '';
        if (currentLang == 'hindi') {
          activeTatparya = activeVerseData['hindiTatparya'] ?? activeVerseData['hindi'] ?? activeVerseData['gujaratiTatparya'] ?? '';
        } else if (currentLang == 'english') {
          activeTatparya = activeVerseData['englishTatparya'] ?? activeVerseData['english'] ?? activeVerseData['gujaratiTatparya'] ?? '';
        }

        final verseKey = 'ch_${_chapterNo}_v_$activeVerseNo';
        final isSaved = _gitaController.isBookmarked(verseKey);

        String translationHeader = 'સરળ ભાવાનુવાદ (GUJARATI)';
        String commentaryHeader = 'ગૂઢ તાત્પર્ય અને આધ્યાત્મિક રહસ્યાર્થ (Commentary)';
        String messageHeader = 'શ્રીકૃષ્ણ સંદેશ (Divine Life Message)';
        String wordHeader = 'શબ્દાર્થ અને પદચ્છેદ (Word Meaning)';

        if (currentLang == 'hindi') {
          translationHeader = 'सरल भावार्थ एवं व्याख्या (HINDI)';
          commentaryHeader = 'गूढ़ तात्पर्य एवं आध्यात्मिक संदेश (Commentary)';
          messageHeader = 'श्रीकृष्ण संदेश (दिव्य जीवन प्रेरणा)';
          wordHeader = 'शब्दार्थ एवं पदच्छेद (Word Meanings)';
        } else if (currentLang == 'english') {
          translationHeader = 'English Translation & Meaning (ENGLISH)';
          commentaryHeader = 'Spiritual Commentary & Deeper Purport';
          messageHeader = 'Lord Krishna\'s Life Wisdom Message';
          wordHeader = 'Word-by-Word Sanskrit Breakdown';
        }

        return Container(
          height: MediaQuery.of(context).size.height * 0.92,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF130F20) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            children: [
              // Drag Handle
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
                        'Adhyay $_chapterNo',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getChapterTitle(currentLang),
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            _sanskritName,
                            style: const TextStyle(color: AppTheme.saffronPrimary, fontSize: 12, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    _languageChip('ગુજરાતી', 'gujarati'),
                    const SizedBox(width: 4),
                    _languageChip('हिन्दी', 'hindi'),
                    const SizedBox(width: 4),
                    _languageChip('ENG', 'english'),
                  ],
                ),
              ),
              const Divider(height: 20),

              // Verse Details Scrollable Body
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Verse Number, Audio & Bookmark Actions
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.saffronPrimary.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'Shloka $activeVerseNo / $_totalVerses',
                              style: const TextStyle(
                                color: AppTheme.saffronPrimary,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            tooltip: isPlaying ? 'Pause Audio' : 'Play Shloka Audio',
                            onPressed: () {
                              if (!isAccessible) {
                                _showUnlockDialog();
                                return;
                              }
                              if (isPlaying) {
                                _gitaController.pauseAudio();
                              } else {
                                _gitaController.startAudioFromVerse(_chapterNo, activeVerseNo, totalVersesInChapter: _totalVerses);
                              }
                            },
                            icon: Icon(
                              isPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                              color: AppTheme.saffronPrimary,
                              size: 28,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Bookmark Shloka',
                            onPressed: () {
                              _gitaController.toggleBookmark(verseKey);
                              Get.snackbar(
                                isSaved ? 'Bookmark Removed' : 'Shloka Bookmarked 🪷',
                                isSaved ? 'Removed from saved shlokas' : 'Saved Adhyay $_chapterNo Verse $activeVerseNo to bookmarks',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppTheme.saffronPrimary,
                                colorText: Colors.white,
                                duration: const Duration(seconds: 2),
                              );
                            },
                            icon: Icon(
                              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              color: isSaved ? AppTheme.saffronPrimary : Colors.grey,
                            ),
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

                      if (!isAccessible) ...[
                        _buildLockedCard(activeVerseNo, theme, isDark),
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
                              color: isPlaying ? AppTheme.saffronPrimary : AppTheme.saffronPrimary.withValues(alpha: 0.3),
                              width: isPlaying ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('॥ श्रीमद्भगवद्गीता ॥', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.saffronPrimary)),
                                  if (isPlaying) ...[
                                    const SizedBox(width: 8),
                                    const Text('🔊 Reciting...', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.saffronPrimary)),
                                  ],
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                sanskrit,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: 'Devanagari',
                                  fontSize: _gitaController.fontSize.value + 3,
                                  fontWeight: FontWeight.w900,
                                  height: 1.8,
                                  color: isDark ? const Color(0xFFFFE8D6) : const Color(0xFF431407),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // English Transliteration
                        _detailCard('Recitation / Transliteration', transliteration, theme, isDark, italic: true, fontSize: _gitaController.fontSize.value - 2),
                        const SizedBox(height: 14),

                        // Word-by-Word Sanskrit Breakdown (શબ્દાર્થ અને પદચ્છેદ)
                        if (activeVerseData['wordMeanings'] != null && (activeVerseData['wordMeanings'] as String).isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _detailCard(wordHeader, activeVerseData['wordMeanings'] as String, theme, isDark, fontSize: _gitaController.fontSize.value - 1, headerColor: AppTheme.tulsiEmerald),
                          )
                        else if (padachhed.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _detailCard('પદચ્છેદ અને વ્યાકરણ (Breakdown)', padachhed, theme, isDark, fontSize: _gitaController.fontSize.value - 2),
                          ),

                        // Translation Box
                        _detailCard(translationHeader, activeTranslation, theme, isDark, fontSize: _gitaController.fontSize.value, headerColor: AppTheme.saffronPrimary),
                        const SizedBox(height: 14),

                        // Deep Commentary & Tatparya (ગૂઢ તાત્પર્ય અને ભાષ્ય)
                        if (activeTatparya.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _detailCard(commentaryHeader, activeTatparya, theme, isDark, fontSize: _gitaController.fontSize.value - 1, headerColor: AppTheme.royalAmethyst),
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
                              Row(
                                children: [
                                  const Text('🪷', style: TextStyle(fontSize: 15)),
                                  const SizedBox(width: 6),
                                  Text(
                                    messageHeader,
                                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppTheme.saffronPrimary),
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

              // Bottom Audio Player & Navigation Controls
              Container(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B1629) : Colors.white,
                  border: Border(top: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                ),
                child: Row(
                  children: [
                    // Previous Shloka Button
                    IconButton.filledTonal(
                      tooltip: 'Previous Shloka',
                      onPressed: activeVerseNo > 1
                          ? () {
                              final prevNo = activeVerseNo - 1;
                              _gitaController.currentVerseIndex.value = prevNo;
                              _gitaController.saveProgress(_chapterNo, prevNo, _chapterName);
                              if (isPlaying) {
                                _gitaController.startAudioFromVerse(_chapterNo, prevNo, totalVersesInChapter: _totalVerses);
                              }
                            }
                          : null,
                      icon: const Icon(Icons.skip_previous_rounded),
                    ),
                    const SizedBox(width: 8),

                    // Main Recite / Pause Audio Button
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.saffronPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        onPressed: () {
                          if (!isAccessible) {
                            _showUnlockDialog();
                            return;
                          }
                          if (isPlaying) {
                            _gitaController.pauseAudio();
                          } else {
                            _gitaController.startAudioFromVerse(_chapterNo, activeVerseNo, totalVersesInChapter: _totalVerses);
                          }
                        },
                        icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                        label: Text(
                          isPlaying ? 'Pause Recitation' : 'Recite Shloka 🔊',
                          style: const TextStyle(fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Next Shloka Button
                    IconButton.filledTonal(
                      tooltip: 'Next Shloka',
                      onPressed: activeVerseNo < _totalVerses
                          ? () {
                              final nextNo = activeVerseNo + 1;
                              _gitaController.currentVerseIndex.value = nextNo;
                              _gitaController.saveProgress(_chapterNo, nextNo, _chapterName);
                              if (isPlaying) {
                                if (!_gitaController.isVerseAccessible(_chapterNo, nextNo)) {
                                  _gitaController.stopAudio();
                                  _showUnlockDialog();
                                } else {
                                  _gitaController.startAudioFromVerse(_chapterNo, nextNo, totalVersesInChapter: _totalVerses);
                                }
                              }
                            }
                          : null,
                      icon: const Icon(Icons.skip_next_rounded),
                    ),
                    const SizedBox(width: 4),

                    // Loop Toggle Button
                    IconButton(
                      tooltip: isLooping ? 'Disable Loop' : 'Enable Infinite Loop',
                      onPressed: () => _gitaController.toggleLoop(),
                      icon: Icon(
                        isLooping ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                        color: isLooping ? AppTheme.saffronPrimary : Colors.grey,
                      ),
                    ),

                    // Speed Toggle Pill
                    InkWell(
                      borderRadius: BorderRadius.circular(10),
                      onTap: () {
                        final sp = _gitaController.playbackSpeed.value;
                        if (sp == 1.0) {
                          _gitaController.setPlaybackSpeed(1.25);
                        } else if (sp == 1.25) {
                          _gitaController.setPlaybackSpeed(1.5);
                        } else if (sp == 1.5) {
                          _gitaController.setPlaybackSpeed(0.8);
                        } else {
                          _gitaController.setPlaybackSpeed(1.0);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.saffronPrimary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${_gitaController.playbackSpeed.value}x',
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppTheme.saffronPrimary),
                        ),
                      ),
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

  Widget _languageChip(String label, String langKey) {
    return Obx(() {
      final isSelected = _gitaController.selectedLanguage.value == langKey;
      return InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _gitaController.setLanguage(langKey),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.saffronPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? AppTheme.saffronPrimary : Colors.grey.withValues(alpha: 0.4)),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: isSelected ? Colors.white : null),
          ),
        ),
      );
    });
  }

  Widget _detailCard(String title, String content, ThemeData theme, bool isDark, {bool italic = false, double fontSize = 14, Color? headerColor}) {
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

  Widget _buildLockedCard(int verseNo, ThemeData theme, bool isDark) {
    final currentLimit = _gitaController.getUnlockedVerseLimit(_chapterNo);
    final startVerse = (verseNo > currentLimit) ? verseNo : (currentLimit + 1);
    final endVerse = (startVerse + 4).clamp(1, _totalVerses);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF241A38) : const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.4), width: 1.5),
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
            'પ્રથમ ૨ શ્લોક મફત છે. આગળના ૫ શ્લોકો (શ્લોક $startVerse થી $endVerse) અનલૉક કરવા ૧ નાનો વિડીયો જુઓ.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: theme.colorScheme.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 14),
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
              onPressed: () => _showUnlockDialog(targetVerse: verseNo),
              icon: const Icon(Icons.play_circle_fill_rounded, size: 22),
              label: Text('વિડીયો જુઓ (શ્લોક $startVerse-$endVerse) 🎁', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }

  void _showUnlockDialog({int? targetVerse}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentLimit = _gitaController.getUnlockedVerseLimit(_chapterNo);
    final startVerse = (targetVerse != null && targetVerse > currentLimit) ? targetVerse : (currentLimit + 1);
    final endVerse = (startVerse + 4).clamp(1, _totalVerses);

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
                ),
                child: const Text('🪷', style: TextStyle(fontSize: 40)),
              ),
              const SizedBox(height: 18),
              const Text(
                'આગળના ૫ શ્લોકો અનલૉક કરો',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'અધ્યાય $_chapterNo ના શ્લોક $startVerse થી $endVerse, અર્થ અને સંસ્કૃત ઓડિયો સાંભળવા ૧ નાનો વિડીયો જુઓ.',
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
              // Option 1: Rewarded Ad (Unlocks next 5 verses)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.saffronPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    AdService.showRewarded(
                      onEarnedReward: (reward) async {
                        Get.back();
                        await _gitaController.unlockNextVersesBatch(_chapterNo, batchSize: 5, targetVerse: startVerse);
                        await AuthController.to.addKarma(100, reason: 'Gita Ad Reward');
                        _gitaController.startAudioFromVerse(_chapterNo, startVerse, totalVersesInChapter: _totalVerses);
                        Get.snackbar(
                          '🎉 શ્લોક $startVerse થી $endVerse અનલૉક!',
                          'તમે હવે આગળના ૫ શ્લોકો અને ઓડિયો જોઈ શકો છો. તમને ૧૦૦ બોનસ કર્મા મળ્યા!',
                          backgroundColor: const Color(0xFF059669),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      },
                      onFailed: () {
                        Get.snackbar('Ad Loading...', 'જાહેરાત લોડ થઈ રહી છે, કૃપા કરીને થોડીવાર પછી ફરી પ્રયાસ કરો.', snackPosition: SnackPosition.BOTTOM);
                      },
                    );
                  },
                  icon: const Icon(Icons.play_circle_fill_rounded),
                  label: Text('વિડીયો જુઓ ($startVerse-$endVerse અનલૉક) 🎁', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              ),
              const SizedBox(height: 10),
              // Option 2: 150 Karma Points for 5 verses
              SizedBox(
                width: double.infinity,
                child: Obx(() {
                  final myKarma = AuthController.to.karmaPoints.value;
                  final hasEnough = myKarma >= 150;
                  return OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: hasEnough ? AppTheme.goldAccent : Colors.grey.withValues(alpha: 0.4), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: () async {
                      if (hasEnough) {
                        Get.back();
                        final success = await AuthController.to.spendKarma(150, reason: 'Unlock Gita Chapter $_chapterNo Verses $startVerse-$endVerse');
                        if (success) {
                          await _gitaController.unlockNextVersesBatch(_chapterNo, batchSize: 5, targetVerse: startVerse);
                          _gitaController.startAudioFromVerse(_chapterNo, startVerse, totalVersesInChapter: _totalVerses);
                          Get.snackbar(
                            '✨ શ્લોક $startVerse થી $endVerse અનલૉક!',
                            'આગળના ૫ શ્લોકો સફળતાપૂર્વક Ad-Free અનલૉક થયા!',
                            backgroundColor: const Color(0xFFD97706),
                            colorText: Colors.white,
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        }
                      } else {
                        Get.snackbar(
                          'અપૂરતા કર્મા પોઈન્ટ્સ 🪙',
                          'આ વિકલ્પ માટે ૧૫૦ કર્મા જરૂરી છે (તમારી પાસે: $myKarma). વિડીયો જોઈને અથવા જપમાળા/ક્વિઝ દ્વારા કર્મા મેળવો!',
                          backgroundColor: const Color(0xFFDC2626),
                          colorText: Colors.white,
                          snackPosition: SnackPosition.BOTTOM,
                        );
                      }
                    },
                    icon: const Text('🪙', style: TextStyle(fontSize: 16)),
                    label: Text(
                      '૧૫૦ કર્મા વાપરો (૫ શ્લોકો) [તમારી પાસે: $myKarma]',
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Obx(() {
      final currentLang = _gitaController.selectedLanguage.value;
      final displayTitle = _getChapterTitle(currentLang);
      final displaySummary = _getChapterSummary(currentLang);

      final versesList = _gitaController.getVersesForChapter(_chapterNo, totalVersesCount: _totalVerses);
      final filteredVerses = versesList.where((v) {
        final vNo = v['verseNo'].toString();
        final sanskrit = (v['sanskrit'] as String? ?? '').toLowerCase();
        final guj = (v['gujarati'] as String? ?? '').toLowerCase();
        final hin = (v['hindi'] as String? ?? '').toLowerCase();
        final eng = (v['english'] as String? ?? '').toLowerCase();
        final q = _verseSearchQuery.toLowerCase();
        return q.isEmpty || vNo == q || sanskrit.contains(q) || guj.contains(q) || hin.contains(q) || eng.contains(q);
      }).toList();

      return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) {
          _gitaController.stopAudio();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              tooltip: 'Back',
              onPressed: () {
                _gitaController.stopAudio();
                Get.back();
              },
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Adhyay $_chapterNo: $displayTitle', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
                Text('$_totalVerses Verses • $_sanskritName', style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w700)),
              ],
            ),
          actions: [
            _languageChip('ગુજરાતી', 'gujarati'),
            const SizedBox(width: 4),
            _languageChip('हिन्दी', 'hindi'),
            const SizedBox(width: 4),
            _languageChip('ENG', 'english'),
            const SizedBox(width: 4),
            IconButton(
              tooltip: 'Chant Full Chapter',
              onPressed: () => _openFullVerseDetail(1, startAudio: true),
              icon: const Icon(Icons.volume_up_rounded, color: AppTheme.saffronPrimary),
            ),
          ],
        ),
        body: Column(
          children: [
            // Chapter Hero Overview Card
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: isDark
                    ? const LinearGradient(colors: [Color(0xFF261D3B), Color(0xFF1A1329)])
                    : const LinearGradient(colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)]),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          gradient: AppTheme.saffronGradient,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'Adhyay $_chapterNo',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          displayTitle,
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Obx(() {
                        final isUnlocked = _gitaController.isChapterUnlocked(_chapterNo);
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isUnlocked ? const Color(0xFF059669).withValues(alpha: 0.15) : AppTheme.goldAccent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isUnlocked ? '૨૪ કલાક પાસ ✅' : '૨ શ્લોક મફત 🔒',
                            style: TextStyle(
                              color: isUnlocked ? const Color(0xFF059669) : const Color(0xFFB45309),
                              fontWeight: FontWeight.w900,
                              fontSize: 10,
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    displaySummary,
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),

            // Search Shlokas
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _verseSearchQuery = v),
                decoration: InputDecoration(
                  hintText: currentLang == 'hindi'
                      ? 'श्लोक संख्या या शब्द खोजें (उदा. 1, कर्म)...'
                      : (currentLang == 'english'
                          ? 'Search verse number or text (e.g. 1, karma)...'
                          : 'શ્લોક ક્રમાંક કે શબ્દ શોધો (દા.ત. 1, કર્મ)...'),
                  prefixIcon: const Icon(Icons.search_rounded, size: 20, color: AppTheme.saffronPrimary),
                  filled: true,
                  fillColor: isDark ? const Color(0xFF1B1629) : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                ),
              ),
            ),

            // List of Shlokas in this Chapter
            Expanded(
              child: ListView.separated(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                itemCount: filteredVerses.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final v = filteredVerses[index];
                  final verseNo = v['verseNo'] as int;
                  final sanskrit = v['sanskrit'] as String? ?? '';
                  final gujarati = v['gujarati'] as String? ?? '';
                  final hindi = v['hindi'] as String? ?? '';
                  final english = v['english'] as String? ?? '';

                  String itemTranslation = gujarati;
                  if (currentLang == 'hindi') itemTranslation = hindi.isNotEmpty ? hindi : gujarati;
                  if (currentLang == 'english') itemTranslation = english.isNotEmpty ? english : gujarati;

                  final firstSanskritLine = sanskrit.split('\n').first;

                  return Obx(() {
                    final isAccessible = _gitaController.isVerseAccessible(_chapterNo, verseNo);
                    final isCurrentlyActive = _gitaController.selectedChapter.value == _chapterNo && _gitaController.currentVerseIndex.value == verseNo;

                    return Material(
                      color: isDark ? const Color(0xFF1B1629) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => _openFullVerseDetail(verseNo),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: isCurrentlyActive
                                  ? AppTheme.saffronPrimary
                                  : (isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.06)),
                              width: isCurrentlyActive ? 1.5 : 1.0,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: isAccessible ? AppTheme.saffronPrimary.withValues(alpha: 0.15) : Colors.grey.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    '$verseNo',
                                    style: TextStyle(
                                      color: isAccessible ? AppTheme.saffronPrimary : Colors.grey,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          'Shloka $verseNo',
                                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                                        ),
                                        const SizedBox(width: 8),
                                        if (!isAccessible)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.redAccent.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text('🔒 લૉક', style: TextStyle(color: Colors.redAccent, fontSize: 9, fontWeight: FontWeight.w900)),
                                          )
                                        else
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF059669).withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: const Text('મફત / અનલૉક ✨', style: TextStyle(color: Color(0xFF059669), fontSize: 9, fontWeight: FontWeight.w800)),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      firstSanskritLine,
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12, height: 1.3),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      itemTranslation,
                                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 11, height: 1.3),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                tooltip: 'Listen to Shloka',
                                onPressed: () => _openFullVerseDetail(verseNo, startAudio: true),
                                icon: Icon(
                                  isAccessible ? Icons.volume_up_rounded : Icons.lock_rounded,
                                  color: isAccessible ? AppTheme.saffronPrimary : Colors.grey,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),
            ),
            const BhaktiBannerAd(),
          ],
        ),
      ),
    );
    });
  }
}
