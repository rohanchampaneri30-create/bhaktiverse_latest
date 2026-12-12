import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/auth_controller.dart';
import '../../core/services/ad_service.dart';
import '../../core/theme/app_theme.dart';

class QuizView extends StatefulWidget {
  const QuizView({super.key});

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _currentIndex = 0;
  int _selectedOption = -1;
  int _score = 0;
  bool _answered = false;
  int _streak = 0;

  @override
  void initState() {
    super.initState();
    AdService.loadInterstitial();
    AdService.loadRewarded();
  }

  final List<Map<String, dynamic>> _questions = [
    {
      'question': 'Who spoke the divine Bhagavad Gita to Arjuna on the battlefield of Kurukshetra?',
      'options': ['Lord Shiva', 'Lord Shri Krishna', 'Lord Brahma', 'Bhishma Pitamah'],
      'correct': 1,
      'explanation': 'Lord Shri Krishna imparted the immortal teachings of the Bhagavad Gita to His dear disciple and friend Arjuna right before the Mahabharata war.',
    },
    {
      'question': 'In which sacred epic is the Bhagavad Gita contained?',
      'options': ['Ramayana', 'Mahabharata (Bhishma Parva)', 'Vishnu Purana', 'Rigveda'],
      'correct': 1,
      'explanation': 'The 700 verses of the Bhagavad Gita form chapters 23 to 40 of the Bhishma Parva in the great epic Mahabharata composed by Sage Ved Vyasa.',
    },
    {
      'question': 'How many total Adhyayas (Chapters) and Shlokas comprise the Bhagavad Gita?',
      'options': ['12 Chapters & 500 Shlokas', '16 Chapters & 600 Shlokas', '18 Chapters & 700 Shlokas', '24 Chapters & 1008 Shlokas'],
      'correct': 2,
      'explanation': 'The Gita consists of exactly 18 Adhyayas divided into three 6-chapter sections: Karma Yoga, Bhakti Yoga, and Jnana Yoga, with 700 sacred shlokas.',
    },
    {
      'question': 'What is the sacred meaning of the term "Nishkama Karma"?',
      'options': ['Abandoning all physical work', 'Performing duty without attachment to results', 'Working only for material gains', 'Praying in isolated forests'],
      'correct': 1,
      'explanation': 'Nishkama Karma is the central pillar of Karma Yoga: dedicating oneself selflessly to righteous duty without anxiety or greed for the fruits (Gita 2.47).',
    },
    {
      'question': 'Which of these is celebrated as the Supreme Person (Purushottama) in Chapter 15?',
      'options': ['The mortal body', 'The Supreme Cosmic Divine', 'The celestial demigods', 'The material universe'],
      'correct': 1,
      'explanation': 'In Chapter 15 (Purushottama Yoga), Lord Krishna reveals that He is beyond both the perishable body and the imperishable soul as the Supreme Divine Consciousness.',
    },
  ];

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
    });
  }

  void _submitAnswer() {
    if (_selectedOption < 0) return;
    final isCorrect = _selectedOption == _questions[_currentIndex]['correct'];
    if (isCorrect) {
      _score++;
      _streak++;
    } else {
      _streak = 0;
    }

    setState(() {
      _answered = true;
    });
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOption = -1;
        _answered = false;
      });
    } else {
      _showResultDialog();
    }
  }

  void _showResultDialog() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final percentage = (_score / _questions.length) * 100;

    String rankTitle = 'Spiritual Seeker 🙏';
    if (percentage == 100) rankTitle = 'Gita Pandit & Scholar 🌟';
    else if (percentage >= 60) rankTitle = 'Wise Bhakta 🪷';

    // Show Interstitial Test Ad on Quiz Finish
    AdService.showInterstitial();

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
                child: const Text('🏆', style: TextStyle(fontSize: 44)),
              ),
              const SizedBox(height: 16),
              const Text('Quiz Completed!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.saffronPrimary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  rankTitle,
                  style: const TextStyle(color: AppTheme.saffronPrimary, fontWeight: FontWeight.w800, fontSize: 13),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'You answered $_score out of ${_questions.length} questions correctly.',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'May this eternal wisdom illuminate your daily life with peace and righteousness.',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant, fontSize: 13, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // Bonus Karma Rewarded Ad Button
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
                        AuthController.to.addKarma(100, reason: 'Quiz Rewarded Ad Bonus');
                        Get.snackbar(
                          '🎉 Bonus Karma Earned!',
                          'તમને ૧૦૦ વધારાના કર્મા પોઈન્ટ્સ મળ્યા છે! (Total: ${AuthController.to.karmaPoints.value})',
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
                  label: const Text('Watch Ad for +100 Bonus Karma 🎁', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12)),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back();
                        Get.back();
                      },
                      child: const Text('Back Home'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        Get.back();
                        setState(() {
                          _currentIndex = 0;
                          _selectedOption = -1;
                          _score = 0;
                          _streak = 0;
                          _answered = false;
                        });
                      },
                      child: const Text('Play Again'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final q = _questions[_currentIndex];
    final options = q['options'] as List<String>;
    final correctIndex = q['correct'] as int;
    final explanation = q['explanation'] as String;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spiritual Wisdom Quiz'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Progress & Score Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.saffronPrimary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Question ${_currentIndex + 1} of ${_questions.length}',
                    style: const TextStyle(
                      color: AppTheme.saffronPrimary,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (_streak > 1) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF9E00).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('🔥 ${_streak}x Streak', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Color(0xFFFF9E00))),
                      ),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF231C36) : Colors.black.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Score: $_score',
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Animated Gradient Progress Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (_currentIndex + 1) / _questions.length,
                minHeight: 8,
                backgroundColor: isDark ? Colors.white10 : Colors.black12,
                valueColor: const AlwaysStoppedAnimation(AppTheme.saffronPrimary),
              ),
            ),
            const SizedBox(height: 20),

            // Question Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B1629) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📜 SCRIPTURE QUESTION', style: TextStyle(color: AppTheme.saffronPrimary, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                  const SizedBox(height: 8),
                  Text(
                    q['question']!,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Options List
            ...List.generate(options.length, (i) {
              final isSelected = _selectedOption == i;
              final isCorrect = i == correctIndex;

              Color borderColor = isDark ? Colors.white12 : Colors.black12;
              Color bgColor = isDark ? const Color(0xFF1B1629) : Colors.white;
              Color optLetterBg = isDark ? Colors.white10 : Colors.black.withValues(alpha: 0.05);
              Color optLetterColor = theme.colorScheme.onSurface;

              if (_answered) {
                if (isCorrect) {
                  bgColor = AppTheme.tulsiEmerald.withValues(alpha: 0.18);
                  borderColor = AppTheme.tulsiEmerald;
                  optLetterBg = AppTheme.tulsiEmerald;
                  optLetterColor = Colors.white;
                } else if (isSelected && !isCorrect) {
                  bgColor = const Color(0xFFEF4444).withValues(alpha: 0.18);
                  borderColor = const Color(0xFFEF4444);
                  optLetterBg = const Color(0xFFEF4444);
                  optLetterColor = Colors.white;
                }
              } else if (isSelected) {
                borderColor = AppTheme.saffronPrimary;
                bgColor = AppTheme.saffronPrimary.withValues(alpha: 0.12);
                optLetterBg = AppTheme.saffronPrimary;
                optLetterColor = Colors.white;
              }

              final optionLetters = ['A', 'B', 'C', 'D'];

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _selectOption(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: borderColor,
                          width: (isSelected || (_answered && isCorrect)) ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: optLetterBg,
                            ),
                            child: Center(
                              child: Text(
                                optionLetters[i],
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13,
                                  color: optLetterColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              options[i],
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
                            ),
                          ),
                          if (_answered && isCorrect)
                            const Icon(Icons.check_circle_rounded, color: AppTheme.tulsiEmerald),
                          if (_answered && isSelected && !isCorrect)
                            const Icon(Icons.cancel_rounded, color: Color(0xFFEF4444)),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),

            // Explanation Card if answered
            if (_answered) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF231C36) : const Color(0xFFFFF8E7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Text('💡', style: TextStyle(fontSize: 14)),
                        SizedBox(width: 6),
                        Text('Vedic Wisdom Context', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppTheme.saffronPrimary)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      explanation,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, height: 1.4, color: isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF422006)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 24),

            // Submit / Next Action Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: _selectedOption < 0
                    ? null
                    : (_answered ? _nextQuestion : _submitAnswer),
                child: Text(
                  _answered
                      ? (_currentIndex == _questions.length - 1 ? 'VIEW RESULTS' : 'NEXT QUESTION')
                      : 'SUBMIT ANSWER',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.5),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
