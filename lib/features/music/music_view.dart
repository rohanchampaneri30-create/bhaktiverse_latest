import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/devotional_audio_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';

class MusicView extends StatefulWidget {
  const MusicView({super.key});

  @override
  State<MusicView> createState() => _MusicViewState();
}

class _MusicViewState extends State<MusicView> {
  final DevotionalAudioController _audioCtrl = DevotionalAudioController.to;
  double _readerFontSize = 14.0;

  @override
  void dispose() {
    _audioCtrl.stopAudio();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final audioCtrl = _audioCtrl;

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        audioCtrl.stopAudio();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: Navigator.canPop(context)
              ? IconButton(
                  tooltip: 'Back',
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () {
                    audioCtrl.stopAudio();
                    Get.back();
                  },
                )
              : null,
          title: Text('music_title'.tr),
          actions: [
            IconButton(
              tooltip: 'Reading & Audio Sanctuary',
              onPressed: () {
                Get.snackbar(
                  '🪷 Devotional Sanctuary',
                  'Read and listen to high-quality audio tracks.',
                  snackPosition: SnackPosition.BOTTOM,
                  backgroundColor: AppTheme.saffronPrimary,
                  colorText: Colors.white,
                );
              },
              icon: const Icon(Icons.auto_stories_rounded),
            ),
          ],
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Box
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 8),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1B1629) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? Colors.white12 : Colors.black12,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  onChanged: (val) => audioCtrl.searchQuery.value = val,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'search_bhajan_hint'.tr,
                    hintStyle: TextStyle(
                      color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                    prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.saffronPrimary, size: 22),
                    suffixIcon: Obx(() {
                      if (audioCtrl.searchQuery.value.isNotEmpty) {
                        return IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () => audioCtrl.searchQuery.value = '',
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  ),
                ),
              ),
            ),

            // Dynamic Category Selector Chips
            Obx(() {
              return SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  itemCount: audioCtrl.categories.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final isSelected = audioCtrl.activeCategoryIndex.value == index;
                    return ChoiceChip(
                      label: Text(
                        audioCtrl.categories[index],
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
                        color: isSelected
                            ? AppTheme.saffronPrimary
                            : (isDark ? Colors.white12 : Colors.black12),
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      onSelected: (_) => audioCtrl.activeCategoryIndex.value = index,
                    );
                  },
                ),
              );
            }),
            const SizedBox(height: 8),

            // Google AdMob Banner
            const BhaktiBannerAd(),

            // Dynamic Track List
            Expanded(
              child: Obx(() {
                final filtered = audioCtrl.filteredTracks;

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('🪷', style: TextStyle(fontSize: 48)),
                        const SizedBox(height: 12),
                        Text(
                          'કોઈ ભજન કે સ્તોત્ર મળ્યું નથી',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'બીજું નામ શોધો અથવા કેટેગરી બદલો',
                          style: TextStyle(
                            fontSize: 12,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    18,
                    0,
                    18,
                    audioCtrl.currentTrack.value != null ? 155 : 30,
                  ),
                  itemCount: filtered.length + 1, // +1 for Hero Spotlight
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _buildHeroSpotlightBanner(context, audioCtrl, theme, isDark);
                    }

                    final track = filtered[index - 1];
                    final id = track['id'] as String? ?? 'track_$index';
                    final title = track['title'] as String? ?? '';
                    final artist = track['artist'] as String? ?? '';
                    final duration = track['duration'] as String? ?? '5:00';
                    final icon = track['icon'] as String? ?? '🪷';
                    final category = track['category'] as String? ?? 'Devotional';
                    final gradientInts = (track['gradient'] as List<dynamic>?) ?? [0xFFFF7A00, 0xFFFFB300];
                    final colors = gradientInts.map((c) => Color(c as int)).toList();

                    final isCurrent = audioCtrl.currentTrack.value?['id'] == id;
                    final isPlaying = isCurrent && audioCtrl.isPlaying.value;
                    final isFav = audioCtrl.isFavorite(id);

                    return Material(
                      color: isDark ? const Color(0xFF1B1629) : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(22),
                        onTap: () => _showLyricsBottomSheet(context, track),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: isCurrent
                                  ? AppTheme.saffronPrimary
                                  : (isDark
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.black.withValues(alpha: 0.06)),
                              width: isCurrent ? 2 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(colors: colors),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Center(
                                      child: Text(
                                        isPlaying ? '🎶' : icon,
                                        style: const TextStyle(fontSize: 22),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 2),
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: AppTheme.saffronPrimary.withValues(alpha: 0.12),
                                                borderRadius: BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                category,
                                                style: const TextStyle(
                                                  color: AppTheme.saffronPrimary,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                artist,
                                                style: TextStyle(
                                                  color: theme.colorScheme.onSurfaceVariant,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Favorite Button
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => audioCtrl.toggleFavorite(id),
                                    icon: Icon(
                                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                      color: isFav ? const Color(0xFFE11D48) : theme.colorScheme.outline,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),

                              // Dual Action Row: [📖 વાંચો (Read)] and [▶ સાંભળો (Listen)]
                              Row(
                                children: [
                                  // READ BUTTON
                                  Expanded(
                                    child: FilledButton.tonalIcon(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: isDark
                                            ? const Color(0xFF2B2044)
                                            : const Color(0xFFF3E8FF),
                                        foregroundColor: AppTheme.royalAmethyst,
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          side: BorderSide(
                                            color: AppTheme.royalAmethyst.withValues(alpha: 0.3),
                                          ),
                                        ),
                                      ),
                                      onPressed: () => _showLyricsBottomSheet(context, track),
                                      icon: const Icon(Icons.menu_book_rounded, size: 16),
                                      label: const Text(
                                        'વાંચો (Read)',
                                        style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),

                                  // LISTEN / PLAY BUTTON
                                  Expanded(
                                    child: FilledButton.icon(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: isPlaying
                                            ? const Color(0xFF10B981)
                                            : AppTheme.saffronPrimary,
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(vertical: 8),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () {
                                        audioCtrl.playTrack(track);
                                        AdService.recordActionAndShowInterstitial(interval: 5);
                                      },
                                      icon: Icon(
                                        isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        isPlaying ? 'પોઝ (Playing)' : 'સાંભળો ($duration)',
                                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ),

        // Dynamic Bottom Floating Media Player Bar
        bottomSheet: Obx(() {
          final curr = audioCtrl.currentTrack.value;
          if (curr == null) return const SizedBox.shrink();

          final title = curr['title'] as String? ?? 'Sacred Bhajan';
          final artist = curr['artist'] as String? ?? 'Divine Frequency';
          final isPlaying = audioCtrl.isPlaying.value;
          final totalSec = (curr['durationSeconds'] as int?) ?? 300;
          final currentSec = audioCtrl.currentSeconds.value;

          return Container(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1730) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.15),
                  blurRadius: 20,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Real-time Seek Slider
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 3,
                    thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                    activeTrackColor: AppTheme.saffronPrimary,
                    inactiveTrackColor: isDark ? Colors.white12 : Colors.black12,
                    thumbColor: AppTheme.saffronPrimary,
                    overlayShape: SliderComponentShape.noOverlay,
                  ),
                  child: Slider(
                    value: audioCtrl.playbackProgress.value.clamp(0.0, 1.0),
                    onChanged: (v) => audioCtrl.seekTo(v),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        audioCtrl.formatSeconds(currentSec),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        audioCtrl.formatSeconds(totalSec),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    // Mini Icon
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: AppTheme.saffronGradient,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          isPlaying ? '🎶' : (curr['icon']?.toString() ?? '🪷'),
                          style: const TextStyle(fontSize: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Track Title & Lyrics quick tap
                    Expanded(
                      child: InkWell(
                        onTap: () => _showLyricsBottomSheet(context, curr),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isPlaying
                                  ? 'Playing • $artist • Tap to Read 📖'
                                  : 'Paused • $artist • Tap to Read 📖',
                              style: const TextStyle(
                                color: AppTheme.saffronPrimary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Loop Toggle
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Repeat / Loop',
                      onPressed: () => audioCtrl.isLooping.value = !audioCtrl.isLooping.value,
                      icon: Icon(
                        Icons.repeat_rounded,
                        color: audioCtrl.isLooping.value ? AppTheme.saffronPrimary : theme.colorScheme.outline,
                        size: 20,
                      ),
                    ),
                    // Previous Track
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => audioCtrl.playPrevious(),
                      icon: const Icon(Icons.skip_previous_rounded, size: 26),
                    ),
                    // Play / Pause
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => audioCtrl.togglePlayPause(),
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        color: AppTheme.saffronPrimary,
                        size: 38,
                      ),
                    ),
                    // Next Track
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => audioCtrl.playNext(),
                      icon: const Icon(Icons.skip_next_rounded, size: 26),
                    ),
                    // Close Player
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      onPressed: () => audioCtrl.stopAudio(),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildHeroSpotlightBanner(
    BuildContext context,
    DevotionalAudioController audioCtrl,
    ThemeData theme,
    bool isDark,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        gradient: AppTheme.divineAuraGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.saffronPrimary.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '✨ DIVINE BHAJAN SPOTLIGHT',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'અચ્યુતમ કેશવમ્',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Achyutam Keshavam Krishna Damodaram • Nitin Devka',
                  style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: const Color(0xFFD9480F),
              padding: const EdgeInsets.all(12),
            ),
            onPressed: () {
              if (audioCtrl.tracks.isNotEmpty) {
                audioCtrl.playTrack(audioCtrl.tracks.first);
              }
            },
            icon: const Icon(Icons.play_arrow_rounded, size: 28),
          ),
        ],
      ),
    );
  }

  void _showLyricsBottomSheet(BuildContext context, Map<String, dynamic> track) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = track['title'] ?? '';
    final sanskrit = track['sanskrit'] ?? '';
    final gujarati = track['gujaratiLyrics'] ?? '';
    final meaning = track['meaning'] ?? '';
    final id = track['id'] ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final audioCtrl = _audioCtrl;
            final isCurrent = audioCtrl.currentTrack.value?['id'] == id;
            final isPlaying = isCurrent && audioCtrl.isPlaying.value;

            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.85,
              ),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1629) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: AppTheme.saffronGradient,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.menu_book_rounded, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Font size zoom controls
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Decrease Font Size',
                        onPressed: () {
                          setModalState(() {
                            if (_readerFontSize > 11) _readerFontSize -= 1.5;
                          });
                        },
                        icon: const Icon(Icons.text_decrease_rounded, size: 20),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Increase Font Size',
                        onPressed: () {
                          setModalState(() {
                            if (_readerFontSize < 24) _readerFontSize += 1.5;
                          });
                        },
                        icon: const Icon(Icons.text_increase_rounded, size: 20),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Listen simultaneously bar inside reader
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppTheme.saffronPrimary.withValues(alpha: 0.15),
                          AppTheme.royalAmethyst.withValues(alpha: 0.12),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppTheme.saffronPrimary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Text('🎧', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            isPlaying ? 'સાથે ઓડિયો વાગી રહ્યો છે...' : 'વાંચતાં વાંચતાં સાથે ઓડિયો સાંભળો',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                          ),
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: isPlaying ? const Color(0xFF10B981) : AppTheme.saffronPrimary,
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: () {
                            setModalState(() {
                              audioCtrl.playTrack(track);
                            });
                          },
                          icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 16),
                          label: Text(
                            isPlaying ? 'Pause' : 'Play Audio',
                            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Sacred Lyrics & Shlokas Reader Content
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (sanskrit.toString().isNotEmpty) ...[
                            const Text(
                              '॥ સંસ્કૃત શ્લોક & મંત્ર ॥',
                              style: TextStyle(
                                color: AppTheme.saffronPrimary,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.saffronPrimary.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.2)),
                              ),
                              child: Text(
                                sanskrit,
                                style: TextStyle(
                                  fontSize: _readerFontSize,
                                  fontWeight: FontWeight.w700,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (gujarati.toString().isNotEmpty) ...[
                            const Text(
                              '॥ ગુજરાતી લિરિક્સ (Gujarati Lyrics) ॥',
                              style: TextStyle(
                                color: AppTheme.royalAmethyst,
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.royalAmethyst.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppTheme.royalAmethyst.withValues(alpha: 0.2)),
                              ),
                              child: Text(
                                gujarati,
                                style: TextStyle(
                                  fontSize: _readerFontSize,
                                  fontWeight: FontWeight.w700,
                                  height: 1.6,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          if (meaning.toString().isNotEmpty) ...[
                            const Text(
                              '॥ દિવ્ય ભાવાર્થ (Divine Meaning) ॥',
                              style: TextStyle(
                                color: Color(0xFF00B4D8),
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: const Color(0xFF00B4D8).withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: const Color(0xFF00B4D8).withValues(alpha: 0.2)),
                              ),
                              child: Text(
                                meaning,
                                style: TextStyle(
                                  fontSize: (_readerFontSize - 1).clamp(10.0, 22.0),
                                  fontWeight: FontWeight.w600,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
