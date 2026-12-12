import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/devotional_audio_controller.dart';
import '../../controllers/gita_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/services/notification_service.dart';
import '../../core/theme/app_theme.dart';
import '../../routes/app_routes.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  void _showEditProfileDialog() {
    final nameCtrl = TextEditingController(text: AuthController.to.displayName.value);
    Get.defaultDialog(
      title: 'edit_name_title'.tr,
      titleStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
      content: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            const Text('🪷', style: TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'edit_name_hint'.tr,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                prefixIcon: const Icon(Icons.edit_note_rounded, color: AppTheme.saffronPrimary),
              ),
            ),
          ],
        ),
      ),
      textConfirm: 'save'.tr,
      textCancel: 'cancel'.tr,
      confirmTextColor: Colors.white,
      buttonColor: AppTheme.saffronPrimary,
      onConfirm: () {
        if (nameCtrl.text.trim().isNotEmpty) {
          AuthController.to.updateDevoteeName(nameCtrl.text.trim());
          Get.back();
          Get.snackbar(
            'Profile Saved 🙏',
            '${nameCtrl.text.trim()}',
            backgroundColor: AppTheme.saffronPrimary,
            colorText: Colors.white,
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      },
    );
  }

  void _showGitaPreferencesSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gita = GitaController.to;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1730) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                '📖 ગીતા વાચન & પઠન સેટિંગ્સ (Gita Settings)',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
              ),
              const SizedBox(height: 16),
              // Font size adjustment
              Obx(() => Row(
                    children: [
                      const Text('શ્લોક અક્ષર સાઇઝ (Font Size):', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      const Spacer(),
                      IconButton(
                        onPressed: () {
                          if (gita.fontSize.value > 12) gita.fontSize.value -= 1;
                        },
                        icon: const Icon(Icons.remove_circle_outline_rounded),
                      ),
                      Text('${gita.fontSize.value.toInt()} sp', style: const TextStyle(fontWeight: FontWeight.w900)),
                      IconButton(
                        onPressed: () {
                          if (gita.fontSize.value < 26) gita.fontSize.value += 1;
                        },
                        icon: const Icon(Icons.add_circle_outline_rounded),
                      ),
                    ],
                  )),
              const Divider(height: 1),
              // Recite Sanskrit first
              Obx(() => SwitchListTile(
                    title: const Text('સંસ્કૃત શ્લોક પહેલા પઠન (Recite Sanskrit First)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    subtitle: const Text('સંસ્કૃત બોલ્યા બાદ અનુવાદ સંભળાવશે', style: TextStyle(fontSize: 11)),
                    activeThumbColor: AppTheme.saffronPrimary,
                    value: gita.reciteSanskritFirst.value,
                    onChanged: (val) => gita.reciteSanskritFirst.value = val,
                  )),
              const Divider(height: 1),
              // Auto play next
              Obx(() => SwitchListTile(
                    title: const Text('આપોઆપ આગળનો શ્લોક (Auto-Play Next Verse)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                    subtitle: const Text('શ્લોક પૂરો થતાં આગળનો શ્લોક ચાલુ થશે', style: TextStyle(fontSize: 11)),
                    activeThumbColor: AppTheme.saffronPrimary,
                    value: gita.isAutoPlayNext.value,
                    onChanged: (val) => gita.isAutoPlayNext.value = val,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  void _showBookmarksSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gitaBookmarks = GitaController.to.bookmarks.toList();
    final favBhajans = DevotionalAudioController.to.favoriteTrackIds.toList();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1730) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              '📑 સાચવેલા બુકમાર્ક્સ & પ્રિય ભજનો',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                children: [
                  Text('📖 Gita Shlokas (${gitaBookmarks.length})', style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.saffronPrimary)),
                  const SizedBox(height: 6),
                  if (gitaBookmarks.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('હજુ સુધી કોઈ ગીતા શ્લોક બુકમાર્ક કર્યો નથી.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    )
                  else
                    ...gitaBookmarks.map((bk) => ListTile(
                          dense: true,
                          leading: const Icon(Icons.bookmark_added_rounded, color: AppTheme.saffronPrimary),
                          title: Text(bk.replaceAll('ch_', 'Adhyay ').replaceAll('_v_', ' Verse '), style: const TextStyle(fontWeight: FontWeight.w800)),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline_rounded, size: 18),
                            onPressed: () {
                              GitaController.to.toggleBookmark(bk);
                              Get.back();
                            },
                          ),
                        )),
                  const Divider(),
                  Text('🎶 Favorite Bhajans (${favBhajans.length})', style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.saffronPrimary)),
                  const SizedBox(height: 6),
                  if (favBhajans.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('હજુ સુધી કોઈ ભજન પસંદગીમાં ઉમેર્યું નથી.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                    )
                  else
                    ...favBhajans.map((id) {
                      final track = DevotionalAudioController.to.tracks.firstWhereOrNull((t) => t['id'] == id);
                      return ListTile(
                        dense: true,
                        leading: const Icon(Icons.favorite_rounded, color: Color(0xFFE11D48)),
                        title: Text(track?['title'] ?? id, style: const TextStyle(fontWeight: FontWeight.w800)),
                        subtitle: Text(track?['artist'] ?? '', style: const TextStyle(fontSize: 11)),
                        trailing: IconButton(
                          icon: const Icon(Icons.play_circle_filled_rounded, color: AppTheme.saffronPrimary),
                          onPressed: () {
                            if (track != null) {
                              DevotionalAudioController.to.playTrack(track);
                              Get.back();
                            }
                          },
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  void _showNotificationSettings() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 28),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1730) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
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
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppTheme.saffronGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.notifications_active_rounded, color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'notif_settings_title'.tr,
                          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                        ),
                        Text(
                          'notif_settings_sub'.tr,
                          style: const TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 12),

              // Master Switch
              Obx(() => SwitchListTile(
                    title: Text('notif_master'.tr, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                    subtitle: Text('notif_master_sub'.tr, style: const TextStyle(fontSize: 11)),
                    activeThumbColor: AppTheme.saffronPrimary,
                    value: NotificationService.isMasterEnabled.value,
                    onChanged: (val) {
                      NotificationService.isMasterEnabled.value = val;
                      NotificationService.savePreferences();
                    },
                  )),
              const Divider(height: 1),

              // 1. Morning Japa
              Obx(() => _notificationSlotItem(
                    title: 'notif_morning'.tr,
                    subtitle: 'notif_morning_sub'.tr,
                    value: NotificationService.isMorningEnabled.value,
                    onChanged: (val) {
                      NotificationService.isMorningEnabled.value = val;
                      NotificationService.savePreferences();
                    },
                    isDark: isDark,
                  )),

              // 2. Mid-day Gita
              Obx(() => _notificationSlotItem(
                    title: 'notif_gita'.tr,
                    subtitle: 'notif_gita_sub'.tr,
                    value: NotificationService.isGitaEnabled.value,
                    onChanged: (val) {
                      NotificationService.isGitaEnabled.value = val;
                      NotificationService.savePreferences();
                    },
                    isDark: isDark,
                  )),

              // 3. Evening Aarti & Bhajan
              Obx(() => _notificationSlotItem(
                    title: 'notif_evening'.tr,
                    subtitle: 'notif_evening_sub'.tr,
                    value: NotificationService.isEveningEnabled.value,
                    onChanged: (val) {
                      NotificationService.isEveningEnabled.value = val;
                      NotificationService.savePreferences();
                    },
                    isDark: isDark,
                  )),

              // 4. Night Streak Saver
              Obx(() => _notificationSlotItem(
                    title: 'notif_streak'.tr,
                    subtitle: 'notif_streak_sub'.tr,
                    value: NotificationService.isStreakEnabled.value,
                    onChanged: (val) {
                      NotificationService.isStreakEnabled.value = val;
                      NotificationService.savePreferences();
                    },
                    isDark: isDark,
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _notificationSlotItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF151022) : const Color(0xFFFBF8F3),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          Switch(
            activeThumbColor: AppTheme.saffronPrimary,
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  void _showThemeSelector() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1730) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Appearance',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(
                Icons.light_mode_rounded,
                color: AppTheme.saffronPrimary,
              ),
              title: const Text(
                'Temple Saffron (Light Mode)',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () {
                AuthController.to.updateThemeMode(ThemeMode.light);
                Get.back();
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.dark_mode_rounded,
                color: AppTheme.royalAmethyst,
              ),
              title: const Text(
                'Midnight Temple (Dark Mode)',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () {
                AuthController.to.updateThemeMode(ThemeMode.dark);
                Get.back();
              },
            ),
            ListTile(
              leading: const Icon(Icons.brightness_auto_rounded),
              title: const Text(
                'System Default',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () {
                AuthController.to.updateThemeMode(ThemeMode.system);
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelector() {
    final languages = [
      {'label': 'ગુજરાતી (Gujarati)', 'name': 'ગુજરાતી', 'code': 'gu'},
      {'label': 'हिन्दी (Hindi)', 'name': 'हिन्दी', 'code': 'hi'},
      {'label': 'English', 'name': 'English', 'code': 'en'},
    ];
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currentCode = Get.locale?.languageCode ?? 'gu';

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1730) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'change_language'.tr,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            const SizedBox(height: 16),
            ...languages.map((lang) {
              final isSelected = currentCode == lang['code'];
              return ListTile(
                title: Text(
                  lang['label']!,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                trailing: isSelected
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppTheme.saffronPrimary,
                      )
                    : null,
                onTap: () {
                  AuthController.to.updateLanguage(lang['name']!);
                  Get.back();
                  Get.snackbar(
                    'lang_updated'.tr,
                    'lang_updated_msg'.tr,
                    backgroundColor: AppTheme.saffronPrimary,
                    colorText: Colors.white,
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text('devotee_sanctuary'.tr)),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 40),
        children: [
          // Devotee Profile Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isDark
                  ? const LinearGradient(
                      colors: [Color(0xFF261D3B), Color(0xFF1A1329)],
                    )
                  : const LinearGradient(
                      colors: [Color(0xFFFFF7ED), Color(0xFFFFEDD5)],
                    ),
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: AppTheme.saffronPrimary.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: AppTheme.saffronGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.saffronPrimary.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const CircleAvatar(
                    radius: 36,
                    backgroundColor: Colors.white,
                    child: Text('🪷', style: TextStyle(fontSize: 36)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Obx(() {
                    final auth = AuthController.to;
                    final name = auth.displayName.value;
                    final title = auth.sadhakTitle;
                    final badge = auth.sadhakBadgeIcon;
                    final points = auth.karmaPoints.value;
                    final progress = auth.sadhakProgress;
                    final target = auth.nextLevelTarget;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              badge,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Edit Devotee Name',
                              onPressed: _showEditProfileDialog,
                              icon: const Icon(Icons.edit_rounded, size: 18, color: AppTheme.saffronPrimary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.saffronPrimary.withValues(
                              alpha: 0.15,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: AppTheme.saffronPrimary,
                              fontWeight: FontWeight.w900,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 6,
                            backgroundColor: isDark
                                ? Colors.white12
                                : Colors.black12,
                            valueColor: const AlwaysStoppedAnimation(
                              AppTheme.saffronPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$points / $target Karma Points (Next Rank 🎯)',
                          style: TextStyle(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 4-Stats Grid
          Obx(() {
            final auth = AuthController.to;
            return Row(
              children: [
                _statCard(
                  '${auth.streakDays.value}',
                  'sadhana_streak'.tr,
                  '🔥',
                  const Color(0xFFFF6D00),
                  theme,
                  isDark,
                ),
                const SizedBox(width: 10),
                _statCard(
                  '${auth.totalChants.value}',
                  'total_chants'.tr,
                  '📿',
                  const Color(0xFF7C3AED),
                  theme,
                  isDark,
                ),
                const SizedBox(width: 10),
                _statCard(
                  '${auth.totalVersesRead.value}',
                  'gita_verses_read'.tr,
                  '📖',
                  const Color(0xFF2563EB),
                  theme,
                  isDark,
                ),
                const SizedBox(width: 10),
                _statCard(
                  '${auth.totalMeditationMinutes.value}m',
                  'mindful_dhyana'.tr,
                  '🧘',
                  const Color(0xFF059669),
                  theme,
                  isDark,
                ),
              ],
            );
          }),
          const SizedBox(height: 16),

          // Daily Divine Karma Rewarded Bonus Card (50 Karma once per day, hides until next day)
          Obx(() {
            if (AuthController.to.isDailyBlessingClaimedToday.value) {
              return const SizedBox.shrink();
            }
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF2E1A47), const Color(0xFF1E1330)]
                      : [const Color(0xFFFFF3E0), const Color(0xFFFFE0B2)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.saffronPrimary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text('🎁', style: TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'દૈનિક કર્મા આશીર્વાદ (+50 🪙)',
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
                        ),
                        Text(
                          'આજનો ૫૦ કર્મા બોનસ મેળવવા ૧ પવિત્ર વિડીયો જુઓ 🙏',
                          style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.saffronPrimary,
                      foregroundColor: Colors.white,
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    ),
                    onPressed: () {
                      AdService.showRewarded(
                        onEarnedReward: (reward) async {
                          final claimed = await AuthController.to.claimDailyKarmaBlessing();
                          if (claimed) {
                            Get.snackbar(
                              '🎉 દૈનિક આશીર્વાદ પ્રાપ્ત (+50 Karma)',
                              'આજનો આશીર્વાદ સફળતાપૂર્વક મળ્યો છે! હવે આવતીકાલે નવો આશીર્વાદ મળશે. (Total: ${AuthController.to.karmaPoints.value})',
                              backgroundColor: const Color(0xFF059669),
                              colorText: Colors.white,
                              snackPosition: SnackPosition.BOTTOM,
                            );
                          }
                        },
                        onFailed: () {
                          Get.snackbar(
                            'Ad Loading...',
                            'કૃપા કરીને થોડી ક્ષણો પછી ફરી પ્રયાસ કરો.',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                        },
                      );
                    },
                    child: const Text('મેળવો (+50)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                  ),
                ],
              ),
            );
          }),
          // Dynamic Sadhak Milestones & Badges
          _buildSadhakMilestones(theme, isDark),
          const SizedBox(height: 20),

          // Karma Points Redemption & Offerings Store
          _buildKarmaRewardsStore(theme, isDark),
          const SizedBox(height: 24),

          // Preferences & Activity Section
          Text(
            'settings'.tr,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),

          _settingTile(
            Icons.palette_outlined,
            'theme_mode'.tr,
            isDark ? 'Midnight Temple (Dark)' : 'Temple Saffron (Light)',
            _showThemeSelector,
            theme,
            isDark,
          ),
          const SizedBox(height: 8),

          Obx(() => _settingTile(
                Icons.translate_rounded,
                'change_language'.tr,
                AuthController.to.preferredLanguage.value,
                _showLanguageSelector,
                theme,
                isDark,
              )),
          const SizedBox(height: 8),

          Obx(() => _settingTile(
                Icons.notifications_active_outlined,
                'sadhana_notifications'.tr,
                NotificationService.isMasterEnabled.value
                    ? '🌅 06:00 AM, 📖 12:30 PM, 🪔 07:00 PM, 🔥 09:30 PM'
                    : 'Off',
                _showNotificationSettings,
                theme,
                isDark,
              )),
          const SizedBox(height: 8),

          _settingTile(
            Icons.menu_book_rounded,
            'gita_settings'.tr,
            'Font Size, Sanskrit Chanting Order, Auto-Play',
            _showGitaPreferencesSheet,
            theme,
            isDark,
          ),
          const SizedBox(height: 8),

          Obx(() {
            final gitaCount = GitaController.to.bookmarks.length;
            final bhajanCount = DevotionalAudioController.to.favoriteTrackIds.length;
            return _settingTile(
              Icons.bookmark_outline_rounded,
              'saved_bookmarks'.tr,
              '$gitaCount Gita Verses • $bhajanCount Bhajans',
              _showBookmarksSheet,
              theme,
              isDark,
            );
          }),
          const SizedBox(height: 8),

          _settingTile(
            Icons.info_outline_rounded,
            'about_bhaktiverse'.tr,
            'Version 1.0.0+1 • Modern Spiritual Companion',
            () {
              Get.defaultDialog(
                title: 'BhaktiVerse',
                titleStyle: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                ),
                content: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    children: [
                      Text('🪷', style: TextStyle(fontSize: 44)),
                      SizedBox(height: 10),
                      Text(
                        'BhaktiVerse is a sacred companion app designed to bring the eternal wisdom of the Bhagavad Gita, mindful meditation, digital Japa Mala chanting, and soulful devotional music to every seeker’s daily life.',
                        textAlign: TextAlign.center,
                        style: TextStyle(height: 1.45, fontSize: 13),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Created with supreme devotion & care 🙏',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                textConfirm: 'Jai Shri Krishna 🙏',
                onConfirm: () => Get.back(),
                buttonColor: AppTheme.saffronPrimary,
                confirmTextColor: Colors.white,
              );
            },
            theme,
            isDark,
          ),
          const SizedBox(height: 14),

          // Google AdMob Banner
          const BhaktiBannerAd(),
          const SizedBox(height: 14),

          // Privacy Policy Tile
          Material(
            color: isDark ? const Color(0xFF1B1629) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Get.defaultDialog(
                  title: 'પ્રાઇવસી પોલિસી (Privacy Policy)',
                  titleStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                  content: const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text(
                      'BhaktiVerse values your privacy. We collect minimal telemetry and profile data solely for spiritual tracking, Japa counts, and Gita progress synchronization. Your data is encrypted and never shared with third parties.',
                      style: TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                  textConfirm: 'સમજાઈ ગયું (Got It)',
                  confirmTextColor: Colors.white,
                  buttonColor: AppTheme.saffronPrimary,
                  onConfirm: () => Get.back(),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.saffronPrimary.withValues(alpha: 0.25)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.saffronPrimary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.privacy_tip_outlined, color: AppTheme.saffronPrimary, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('પ્રાઇવસી પોલિસી (Privacy Policy)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                          SizedBox(height: 2),
                          Text('Read our data security & privacy commitments', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Delete Account Tile (Google Play Policy Compliance)
          Material(
            color: isDark ? const Color(0xFF1B1629) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Get.defaultDialog(
                  title: 'ખાતું ડિલીટ કરો (Delete Account)',
                  titleStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.redAccent),
                  middleText: 'શું તમે ખરેખર તમારું ભક્તિ ખાતું અને તમામ ડેટા કાયમ માટે ડિલીટ કરવા માંગો છો?',
                  textConfirm: 'હા, ડિલીટ કરો',
                  textCancel: 'રદ કરો',
                  confirmTextColor: Colors.white,
                  buttonColor: Colors.redAccent,
                  onConfirm: () {
                    Get.back();
                    AuthController.to.deleteAccount();
                  },
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.redAccent.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.delete_forever_rounded, color: Colors.redAccent, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ખાતું ડિલીટ કરો (Delete Account)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Colors.redAccent)),
                          SizedBox(height: 2),
                          Text('Permanently remove your account and data', style: TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Colors.grey),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Logout Action Tile
          Material(
            color: isDark ? const Color(0xFF1B1629) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                Get.defaultDialog(
                  title: 'sign_out'.tr,
                  titleStyle: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                  ),
                  middleText: 'Are you sure you want to sign out from your sacred profile?',
                  textConfirm: 'sign_out'.tr,
                  textCancel: 'cancel'.tr,
                  confirmTextColor: Colors.white,
                  buttonColor: Colors.redAccent,
                  onConfirm: () {
                    Get.back();
                    AuthController.to.signOut();
                  },
                );
              },
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'sign_out'.tr,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14,
                              color: Colors.redAccent,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Switch account or sign in with another email',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.redAccent,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 28),

          // App Logo & Sacred Info Footer
          Center(
            child: Column(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.saffronPrimary.withValues(alpha: 0.25),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '॥ ભક્તિવર્સ • Bhaktiverse ॥',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                    letterSpacing: 0.5,
                    color: AppTheme.saffronPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'સનાતન આધ્યાત્મિક યાત્રા • v1.0.0',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(
    String val,
    String label,
    String icon,
    Color color,
    ThemeData theme,
    bool isDark,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1B1629) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          children: [
            Text(icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 6),
            Text(
              val,
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _settingTile(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
    ThemeData theme,
    bool isDark,
  ) {
    return Material(
      color: isDark ? const Color(0xFF1B1629) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.06),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.saffronPrimary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppTheme.saffronPrimary, size: 20),
              ),
              const SizedBox(width: 14),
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
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSadhakMilestones(ThemeData theme, bool isDark) {
    final milestones = [
      {'title': 'સાધક (Seeker)', 'icon': '🥉', 'pts': 0, 'color': const Color(0xFFCD7F32)},
      {'title': 'ભક્ત (Devotee)', 'icon': '🥈', 'pts': 500, 'color': const Color(0xFFC0C0C0)},
      {'title': 'ધર્મ રક્ષક (Guardian)', 'icon': '🥇', 'pts': 1500, 'color': const Color(0xFFFFD700)},
      {'title': 'ગીતા જ્ઞાની (Scholar)', 'icon': '📜', 'pts': 3000, 'color': const Color(0xFF3B82F6)},
      {'title': 'પરમ યોગી (Supreme)', 'icon': '👑', 'pts': 5000, 'color': const Color(0xFF8B5CF6)},
    ];

    return Obx(() {
      final currentPts = AuthController.to.karmaPoints.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'સાધક પદવીઓ (Spiritual Badges)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              Text(
                'તમારી પદવી: ${AuthController.to.sadhakBadgeIcon}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.saffronPrimary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 95,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: milestones.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final m = milestones[index];
                final targetPts = m['pts'] as int;
                final isUnlocked = currentPts >= targetPts;
                final color = m['color'] as Color;

                return Container(
                  width: 110,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1B1629) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: isUnlocked ? color.withValues(alpha: 0.6) : (isDark ? Colors.white10 : Colors.black12),
                      width: isUnlocked ? 1.5 : 1.0,
                    ),
                    boxShadow: isUnlocked
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: isDark ? 0.2 : 0.15),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        m['icon'] as String,
                        style: TextStyle(
                          fontSize: 22,
                          color: isUnlocked ? null : Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        m['title'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: isUnlocked ? theme.colorScheme.onSurface : Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isUnlocked ? 'અનલૉક ✅' : '🔒 ${m['pts']} pts',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: isUnlocked ? const Color(0xFF059669) : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      );
    });
  }

  Widget _buildKarmaRewardsStore(ThemeData theme, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'કર્મા સ્ટોર & દિવ્ય લાભ (Karma Store 🪙)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            Obx(() => Text(
                  '${AuthController.to.karmaPoints.value} 🪙',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFD97706), fontSize: 13),
                )),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1B1629) : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.3)),
          ),
          child: Column(
            children: [
              _karmaStoreItem(
                icon: '📖',
                title: 'ગીતા અધ્યાય ૨૪-કલાક પાસ',
                subtitle: 'કોઈપણ ૧ અધ્યાય Ad-Free વાંચો',
                cost: 500,
                onTap: () {
                  Get.toNamed(AppRoutes.gita);
                  Get.snackbar(
                    'ગીતા શ્લોક અનલૉક 📖',
                    'ગીતામાં કોઈપણ અધ્યાય પસંદ કરી ૫૦૦ કર્મા અથવા ૧ વિડીયો જોઈને અનલૉક કરો.',
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: AppTheme.saffronPrimary,
                    colorText: Colors.white,
                  );
                },
                theme: theme,
                isDark: isDark,
              ),
              const Divider(height: 20),
              _karmaStoreItem(
                icon: '🪔',
                title: 'વર્ચ્યુઅલ દીપ પ્રાગટ્ય (Diya)',
                subtitle: 'ભગવાનના ચરણોમાં દીવો પ્રગટાવો',
                cost: 50,
                onTap: () async {
                  final success = await AuthController.to.spendKarma(50, reason: 'Virtual Diya Offering');
                  if (success) {
                    _openKrishnaLotusFeetPujaModal(isDiya: true);
                  } else {
                    Get.snackbar(
                      'અપૂરતા કર્મા 🪙',
                      'દીવો પ્રગટાવવા ૫૦ કર્મા જરૂરી છે. વિડીયો જોઈને અથવા જપમાળા કરીને કર્મા મેળવો!',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                },
                theme: theme,
                isDark: isDark,
              ),
              const Divider(height: 20),
              _karmaStoreItem(
                icon: '🌺',
                title: 'મહા પુષ્પાંજલિ અર્પણ (Pushpanjali)',
                subtitle: 'તાજા દિવ્ય પુષ્પો પ્રભુને અર્પણ કરો',
                cost: 100,
                onTap: () async {
                  final success = await AuthController.to.spendKarma(100, reason: 'Pushpanjali Offering');
                  if (success) {
                    _openKrishnaLotusFeetPujaModal(isDiya: false);
                  } else {
                    Get.snackbar(
                      'અપૂરતા કર્મા 🪙',
                      'પુષ્પાંજલિ માટે ૧૦૦ કર્મા જરૂરી છે. વિડીયો જોઈને કર્મા મેળવો!',
                      snackPosition: SnackPosition.BOTTOM,
                    );
                  }
                },
                theme: theme,
                isDark: isDark,
              ),
              const Divider(height: 20),
              _karmaStoreItem(
                icon: '🖼️',
                title: 'HD શ્રીકૃષ્ણ વૃંદાવન લીલા વોલપેપર',
                subtitle: '૨૫૦ કર્મા • Exclusive HD ભક્તિ વોલપેપર',
                cost: 250,
                onTap: () async {
                  final auth = AuthController.to;
                  final isAlready = auth.isWallpaperUnlocked('krishna_vrindavan');
                  if (isAlready) {
                    Get.snackbar('વોલપેપર અનલૉક છે 🖼️', 'તમે આ HD વોલપેપર પહેલેથી અનલૉક કરેલ છે!', snackPosition: SnackPosition.BOTTOM);
                  } else {
                    final success = await auth.unlockWallpaper('krishna_vrindavan', 250);
                    if (success) {
                      Get.snackbar('🎉 વોલપેપર અનલૉક!', 'શ્રીકૃષ્ણ HD વોલપેપર સફળતાપૂર્વક અનલૉક થયું!', backgroundColor: const Color(0xFF059669), colorText: Colors.white, snackPosition: SnackPosition.BOTTOM);
                    } else {
                      Get.snackbar('અપૂરતા કર્મા 🪙', 'વોલપેપર માટે ૨૫૦ કર્મા જરૂરી છે.', snackPosition: SnackPosition.BOTTOM);
                    }
                  }
                },
                theme: theme,
                isDark: isDark,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _karmaStoreItem({
    required String icon,
    required String title,
    required String subtitle,
    required int cost,
    required VoidCallback onTap,
    required ThemeData theme,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.saffronPrimary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(icon, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  Text(subtitle, style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFD97706).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD97706).withValues(alpha: 0.3)),
              ),
              child: Text(
                '$cost 🪙',
                style: const TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.w900, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openKrishnaLotusFeetPujaModal({required bool isDiya}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => KrishnaLotusFeetPujaDialog(isDiya: isDiya),
    );
  }
}

/// Interactive Shree Krishna Lotus Feet Puja Dialog (Diya & Pushpanjali)
class KrishnaLotusFeetPujaDialog extends StatefulWidget {
  final bool isDiya;

  const KrishnaLotusFeetPujaDialog({super.key, required this.isDiya});

  @override
  State<KrishnaLotusFeetPujaDialog> createState() => _KrishnaLotusFeetPujaDialogState();
}

class _KrishnaLotusFeetPujaDialogState extends State<KrishnaLotusFeetPujaDialog>
    with SingleTickerProviderStateMixin {
  FlutterTts? _tts;
  AudioPlayer? _sfxPlayer;
  late final AnimationController _glowController;
  late final Animation<double> _glowAnimation;

  final List<_PujaFlowerPetal> _petals = [];
  Timer? _particleTimer;
  int _actionCount = 1;

  @override
  void initState() {
    super.initState();
    _initTtsEngine();
    _initSfxEngine();

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _glowAnimation = Tween<double>(begin: 0.85, end: 1.3).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    if (!widget.isDiya) {
      _spawnPetals(30);
      _particleTimer = Timer.periodic(const Duration(milliseconds: 24), (_) {
        if (!mounted) return;
        if (_petals.isNotEmpty) {
          setState(() {
            for (final p in _petals) {
              p.update();
            }
            _petals.removeWhere((p) => p.isDead);
          });
        }
      });
    }

    // Trigger initial voice chant & haptic after slight frame delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performPujaAction(isInitial: true);
    });
  }

  void _initTtsEngine() {
    try {
      _tts = FlutterTts();
      _tts?.setPitch(0.95).catchError((_) => null);
      _tts?.setSpeechRate(0.50).catchError((_) => null);
      _tts?.setVolume(1.0).catchError((_) => null);
      _tts?.setLanguage('hi-IN').catchError((_) => null);
    } catch (_) {}
  }

  void _initSfxEngine() {
    try {
      _sfxPlayer = AudioPlayer();
      _sfxPlayer?.setVolume(1.0).catchError((_) {});
    } catch (_) {}
  }

  void _spawnPetals(int count) {
    final random = math.Random();
    final flowerSymbols = ['🪷', '🌹', '🌼', '🌸', '🍃', '🌺', '🪷', '🌼'];

    for (int i = 0; i < count; i++) {
      final startX = 30.0 + random.nextDouble() * 260.0;
      final startY = -20.0 - random.nextDouble() * 120.0;
      final targetY = 240.0 + random.nextDouble() * 40.0; // Settle around lotus feet
      final symbol = flowerSymbols[random.nextInt(flowerSymbols.length)];
      final size = 16.0 + random.nextDouble() * 14.0;
      final speedY = 2.0 + random.nextDouble() * 3.5;
      final swaySpeed = 0.03 + random.nextDouble() * 0.05;

      _petals.add(
        _PujaFlowerPetal(
          x: startX,
          y: startY,
          targetY: targetY,
          symbol: symbol,
          size: size,
          speedY: speedY,
          swaySpeed: swaySpeed,
          swayAmplitude: 15.0 + random.nextDouble() * 20.0,
        ),
      );
    }
  }

  void _speakJaiShriKrishna() {
    final lang = AuthController.to.preferredLanguage.value;
    String chant = 'જય શ્રી કૃષ્ણ';
    if (lang.contains('English')) {
      chant = 'Jai Shri Krishna';
    } else if (lang.contains('Hindi') || lang.contains('हिन्दी')) {
      chant = 'जय श्री कृष्ण';
    }

    try {
      _tts?.stop();
      _tts?.speak(chant).catchError((_) => null);
    } catch (_) {}
  }

  void _performPujaAction({bool isInitial = false}) {
    HapticFeedback.heavyImpact();
    Future.delayed(const Duration(milliseconds: 90), () {
      HapticFeedback.vibrate();
    });

    _speakJaiShriKrishna();

    if (!widget.isDiya) {
      // Pushpanjali: play sparkle sound & spawn petals
      try {
        _sfxPlayer?.stop();
        _sfxPlayer?.play(AssetSource('audio/sparkle.wav')).catchError((_) {});
      } catch (_) {}
      if (!isInitial) {
        setState(() {
          _actionCount++;
          _spawnPetals(22);
        });
      }
    } else {
      if (!isInitial) {
        setState(() {
          _actionCount++;
        });
      }
    }
  }

  @override
  void dispose() {
    _particleTimer?.cancel();
    _glowController.dispose();
    try {
      _tts?.stop();
      _sfxPlayer?.dispose();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF160E24) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.goldAccent.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, -6),
          ),
        ],
        border: Border.all(
          color: AppTheme.goldAccent.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.goldAccent.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Divine Header with Krishna Flute & Peacock
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('🦚', style: TextStyle(fontSize: 24)),
                const SizedBox(width: 8),
                Text(
                  widget.isDiya
                      ? 'શ્રીકૃષ્ણ ચરણ દીપ પ્રાગટ્ય'
                      : 'શ્રીકૃષ્ણ ચરણ પુષ્પાંજલિ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(width: 8),
                const Text('🪈', style: TextStyle(fontSize: 24)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'ॐ क्लीं कृष्णाय गोविंदाय गोपीजनवल्लभाय नमः',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.goldAccent,
              ),
            ),
            const SizedBox(height: 14),

            // Interactive Sacred Altar Box with Krishna's Lotus Feet
            Container(
              width: double.infinity,
              height: 290,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xFF221538), const Color(0xFF140B22)]
                      : [const Color(0xFFFFF8E7), const Color(0xFFFFEDD5)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppTheme.goldAccent.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background Golden Radiance Aura
                    AnimatedBuilder(
                      animation: _glowAnimation,
                      builder: (context, child) {
                        return Container(
                          width: 200 * _glowAnimation.value,
                          height: 200 * _glowAnimation.value,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                AppTheme.goldAccent.withValues(
                                  alpha: widget.isDiya ? 0.35 : 0.2,
                                ),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        );
                      },
                    ),

                    // Shree Krishna Deity Avatar Vignette
                    Positioned(
                      top: 18,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF1E3A8A), Color(0xFF3B82F6)],
                              ),
                              border: Border.all(
                                color: AppTheme.goldAccent,
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.goldAccent.withValues(alpha: 0.4),
                                  blurRadius: 14,
                                ),
                              ],
                            ),
                            child: const Text('🦚', style: TextStyle(fontSize: 32)),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            '॥ ભગવાન શ્રીકૃષ્ણ ॥',
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Sacred Lotus Feet Altar (ચરણ કમળ પાદુકા)
                    Positioned(
                      bottom: 24,
                      child: GestureDetector(
                        onTap: () => _performPujaAction(),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Lotus flowers & Holy Feet Row
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text('🪷', style: TextStyle(fontSize: 26)),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFFFFB300),
                                        Color(0xFFFF6D00),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(18),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.amber.withValues(alpha: 0.6),
                                        blurRadius: 12,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: const [
                                      Text('👣', style: TextStyle(fontSize: 24)),
                                      SizedBox(width: 6),
                                      Text(
                                        'શ્રી ચરણ કમળ',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text('🪷', style: TextStyle(fontSize: 26)),
                              ],
                            ),
                            const SizedBox(height: 10),

                            // Glowing Animated Diya at Lotus Feet (When in Diya Mode)
                            if (widget.isDiya)
                              AnimatedBuilder(
                                animation: _glowAnimation,
                                builder: (context, child) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.amber,
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.orange.withValues(
                                            alpha: 0.5 * _glowAnimation.value,
                                          ),
                                          blurRadius: 18 * _glowAnimation.value,
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Text('🪔', style: TextStyle(fontSize: 22)),
                                        SizedBox(width: 6),
                                        Text(
                                          'અખંડ ઘીનો દીવો પ્રગટિત ✨',
                                          style: TextStyle(
                                            color: Color(0xFFFF6D00),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              )
                            else
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.pink.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.pinkAccent.withValues(alpha: 0.4),
                                  ),
                                ),
                                child: const Text(
                                  '🌸 પાવન પુષ્પો અર્પિત 🪷',
                                  style: TextStyle(
                                    color: Color(0xFFE11D48),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // Falling Flower Petals Animation (Pushpanjali Mode)
                    if (!widget.isDiya)
                      ..._petals.map((petal) {
                        return Positioned(
                          left: petal.currentX,
                          top: petal.currentY,
                          child: Transform.rotate(
                            angle: petal.rotation,
                            child: Text(
                              petal.symbol,
                              style: TextStyle(
                                fontSize: petal.size,
                                shadows: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Sacred Blessing Text
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF221638) : const Color(0xFFFFF7ED),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.saffronPrimary.withValues(alpha: 0.25),
                ),
              ),
              child: Text(
                widget.isDiya
                    ? 'ॐ तमसो मा ज्योतिर्गमय ।\nશ્રીકૃષ્ણના ચરણ કમળમાં દિવ્ય દીપ પ્રાગટ્ય થયું છે. જય શ્રી કૃષ્ણ! 🙏'
                    : 'ॐ नमो भगवते वासुदेवाय ।\nશ્રીકૃષ્ણના ચરણોમાં કમળ અને ગુલાબની પાવન પુષ્પાંજલિ અર્પણ થઈ છે. જય શ્રી કૃષ્ણ! 🙏',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  height: 1.45,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Action Buttons Row (Re-offer / Chant & Close)
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: widget.isDiya
                          ? const Color(0xFFFF6D00)
                          : const Color(0xFFE11D48),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 3,
                    ),
                    onPressed: () => _performPujaAction(),
                    icon: Text(
                      widget.isDiya ? '🪔' : '🪷',
                      style: const TextStyle(fontSize: 20),
                    ),
                    label: Text(
                      widget.isDiya
                          ? 'દીપ અર્પણ & જય શ્રી કૃષ્ણ ($_actionCount)'
                          : 'વધુ પુષ્પો અર્પણ કરો ($_actionCount)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text(
                    'પ્રણામ 🙏',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Particle model for falling Pushpanjali petals inside the Puja Dialog
class _PujaFlowerPetal {
  double x;
  double y;
  final double targetY;
  final String symbol;
  final double size;
  final double speedY;
  final double swaySpeed;
  final double swayAmplitude;

  double _time = 0.0;
  double rotation = 0.0;
  bool isDead = false;

  _PujaFlowerPetal({
    required this.x,
    required this.y,
    required this.targetY,
    required this.symbol,
    required this.size,
    required this.speedY,
    required this.swaySpeed,
    required this.swayAmplitude,
  });

  double get currentX => x + math.sin(_time) * swayAmplitude;
  double get currentY => y;

  void update() {
    _time += swaySpeed;
    rotation += 0.03;

    if (y < targetY) {
      y += speedY;
    } else {
      y = targetY;
      _time += 0.01;
      if (_time > 12.0) {
        isDead = true;
      }
    }
  }
}
