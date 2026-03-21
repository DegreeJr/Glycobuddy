// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../providers/user_provider.dart';

class RiskAssessmentScreen extends StatefulWidget {
  const RiskAssessmentScreen({super.key});

  @override
  State<RiskAssessmentScreen> createState() => _RiskAssessmentScreenState();
}

class _RiskAssessmentScreenState extends State<RiskAssessmentScreen> {
  int _currentQuestion = 0;
  int _totalScore = 0;
  bool _isComplete = false;
  bool _isSaving = false;
  String? _selectedAnswer;

  static const List<Map<String, dynamic>> _questions = [
    {
      'question': 'How often do you consume sugary drinks?',
      'subtitle':
          'Includes soda, sweetened coffee, energy drinks, and fruit juice with added sugar.',
      'options': [
        {'text': 'Rarely or never', 'icon': Icons.energy_savings_leaf, 'score': 0},
        {'text': '1–3 times per week', 'icon': Icons.coffee, 'score': 1},
        {'text': '4–6 times per week', 'icon': Icons.local_bar, 'score': 2},
        {'text': 'Once or more daily', 'icon': Icons.warning_amber, 'score': 3},
      ],
    },
    {
      'question': 'How would you describe your daily physical activity?',
      'subtitle':
          'Think about your average routine over the last 2 weeks.',
      'options': [
        {'text': 'Active (exercise daily)', 'icon': Icons.directions_run, 'score': 0},
        {'text': 'Moderate (3–5x a week)', 'icon': Icons.directions_walk, 'score': 1},
        {'text': 'Light (1–2x a week)', 'icon': Icons.accessibility_new, 'score': 2},
        {'text': 'Sedentary (rarely move)', 'icon': Icons.chair, 'score': 3},
      ],
    },
    {
      'question': 'How often do you eat packaged or processed snacks?',
      'subtitle':
          'Biscuits, chips, candy, instant noodles, etc.',
      'options': [
        {'text': 'Rarely or never', 'icon': Icons.block, 'score': 0},
        {'text': '1–3 times per week', 'icon': Icons.restaurant, 'score': 1},
        {'text': '4–6 times per week', 'icon': Icons.fastfood, 'score': 2},
        {'text': 'Every day', 'icon': Icons.shopping_basket, 'score': 3},
      ],
    },
    {
      'question': 'Does any family member have diabetes?',
      'subtitle':
          'Family history is a significant risk factor.',
      'options': [
        {'text': 'No family history', 'icon': Icons.family_restroom, 'score': 0},
        {'text': 'Extended family only', 'icon': Icons.people_outline, 'score': 1},
        {'text': 'One parent or sibling', 'icon': Icons.person, 'score': 2},
        {'text': 'Both parents', 'icon': Icons.people, 'score': 3},
      ],
    },
    {
      'question': 'How many hours of quality sleep do you get per night?',
      'subtitle':
          'Consistent sleep affects insulin sensitivity.',
      'options': [
        {'text': '7–9 hours (optimal)', 'icon': Icons.nightlight_round, 'score': 0},
        {'text': '6–7 hours', 'icon': Icons.bedtime, 'score': 1},
        {'text': '5–6 hours', 'icon': Icons.alarm, 'score': 2},
        {'text': 'Less than 5 hours', 'icon': Icons.alarm_off, 'score': 3},
      ],
    },
    {
      'question': 'How do you handle stress in your daily life?',
      'subtitle':
          'Chronic stress elevates cortisol, which can raise blood sugar.',
      'options': [
        {'text': 'Well (exercise, hobbies)', 'icon': Icons.self_improvement, 'score': 0},
        {'text': 'Manageable', 'icon': Icons.spa, 'score': 1},
        {'text': 'Often stressed', 'icon': Icons.sentiment_dissatisfied, 'score': 2},
        {'text': 'Chronically overwhelmed', 'icon': Icons.crisis_alert, 'score': 3},
      ],
    },
    {
      'question': 'How much water do you drink per day?',
      'subtitle':
          'Proper hydration helps regulate blood sugar levels.',
      'options': [
        {'text': '8+ glasses (2L+)', 'icon': Icons.water_drop, 'score': 0},
        {'text': '5–7 glasses', 'icon': Icons.local_drink, 'score': 1},
        {'text': '3–4 glasses', 'icon': Icons.water, 'score': 2},
        {'text': 'Less than 3 glasses', 'icon': Icons.no_drinks, 'score': 3},
      ],
    },
    {
      'question': 'How often do you eat vegetables and fruits?',
      'subtitle':
          'Fiber-rich foods slow sugar absorption.',
      'options': [
        {'text': 'Every meal', 'icon': Icons.eco, 'score': 0},
        {'text': 'Once daily', 'icon': Icons.grass, 'score': 1},
        {'text': 'A few times a week', 'icon': Icons.energy_savings_leaf, 'score': 2},
        {'text': 'Rarely', 'icon': Icons.no_food, 'score': 3},
      ],
    },
  ];

  void _selectAnswer(int score, String text) {
    setState(() => _selectedAnswer = text);
    Future.delayed(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      setState(() {
        _totalScore += score;
        _selectedAnswer = null;
        if (_currentQuestion < _questions.length - 1) {
          _currentQuestion++;
        } else {
          _isComplete = true;
          _saveResult();
        }
      });
    });
  }

  Future<void> _saveResult() async {
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 600)); // mock network call
    
    if (mounted) {
      context.read<UserProvider>().setRiskScore(_totalScore);
      setState(() => _isSaving = false);
    }
  }

  void _restart() {
    setState(() {
      _currentQuestion = 0;
      _totalScore = 0;
      _isComplete = false;
      _selectedAnswer = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: _buildAppBar(),
      body: _isComplete ? _buildResultView() : _buildQuizView(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 1,
      shadowColor: Colors.black.withOpacity(0.08),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.bubble_chart, color: AppTheme.primaryColor, size: 26),
          const SizedBox(width: 8),
          Text(
            'Glycobuddy',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryColor,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
      centerTitle: true,
    );
  }

  Widget _buildQuizView() {
    final q = _questions[_currentQuestion];
    final progress = (_currentQuestion + 1) / _questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Progress header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CURRENT PROGRESS',
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  Text(
                    'Question ${_currentQuestion + 1} of ${_questions.length}',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.onSurface,
                    ),
                  ),
                ],
              ),
              Text(
                '${(progress * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.secondaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: AppTheme.surfaceContainerHighest,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.secondaryColor),
            ),
          ),
          const SizedBox(height: 28),
          // Question card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q['question'],
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.onSurface,
                    height: 1.3,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  q['subtitle'],
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    color: AppTheme.onSurfaceVariant,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Options
          ...(q['options'] as List<Map<String, dynamic>>).map((option) {
            final isSelected = _selectedAnswer == option['text'];
            return GestureDetector(
              onTap: () => _selectAnswer(option['score'], option['text']),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.primaryFixed
                      : AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? AppTheme.primaryColor
                        : AppTheme.outlineVariant.withOpacity(0.3),
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isSelected ? 0.08 : 0.03),
                      blurRadius: isSelected ? 12 : 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryColor.withOpacity(0.15)
                            : AppTheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        option['icon'] as IconData,
                        color: isSelected
                            ? AppTheme.primaryColor
                            : AppTheme.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        option['text'],
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppTheme.primaryColor
                              : AppTheme.onSurface,
                        ),
                      ),
                    ),
                    if (isSelected)
                      const Icon(Icons.check_circle,
                          color: AppTheme.primaryColor, size: 20),
                  ],
                ),
              ),
            );
          }).toList(),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () {
                // Skip — add 0 score
                _selectAnswer(0, '');
              },
              child: Text(
                'Skip for now',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  color: AppTheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultView() {
    final maxScore = _questions.length * 3;
    final percentage = _totalScore / maxScore;

    final String riskLevel;
    final Color riskColor;
    final IconData riskIcon;
    final String riskTitle;
    final String riskDescription;
    final List<String> recommendations;

    if (percentage < 0.33) {
      riskLevel = 'LOW RISK';
      riskColor = AppTheme.secondaryColor;
      riskIcon = Icons.verified_outlined;
      riskTitle = 'Great Job! 🎉';
      riskDescription =
          'Your current lifestyle shows low risk for sugar-related health issues. Keep up the healthy habits!';
      recommendations = [
        'Continue your current diet and exercise habits',
        'Get a regular health check-up annually',
        'Monitor sugar intake during festive seasons',
      ];
    } else if (percentage < 0.66) {
      riskLevel = 'MEDIUM RISK';
      riskColor = AppTheme.tertiaryColor;
      riskIcon = Icons.warning_amber_outlined;
      riskTitle = 'Some Areas to Watch';
      riskDescription =
          'You have moderate risk factors. Small lifestyle adjustments now can significantly reduce your risk over time.';
      recommendations = [
        'Reduce sugary drink consumption',
        'Increase physical activity to at least 30 min/day',
        'Add more vegetables to every meal',
        'Get a fasting blood glucose test',
      ];
    } else {
      riskLevel = 'HIGH RISK';
      riskColor = AppTheme.primaryColor;
      riskIcon = Icons.crisis_alert;
      riskTitle = 'Action Needed';
      riskDescription =
          'Your responses indicate several high-risk factors. We strongly recommend consulting a healthcare provider.';
      recommendations = [
        'Consult a doctor or dietitian immediately',
        'Eliminate sugary beverages from your diet',
        'Start a structured exercise routine',
        'Monitor blood sugar regularly',
        'Reduce processed food intake significantly',
      ];
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Result hero card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  riskColor,
                  riskColor.withOpacity(0.7),
                ],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: riskColor.withOpacity(0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(riskIcon, color: Colors.white, size: 32),
                ),
                const SizedBox(height: 16),
                Text(
                  riskTitle,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(color: Colors.white.withOpacity(0.4)),
                  ),
                  child: Text(
                    riskLevel,
                    style: GoogleFonts.beVietnamPro(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$_totalScore / $maxScore',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'points',
                      style: GoogleFonts.beVietnamPro(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  riskDescription,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.beVietnamPro(
                    fontSize: 13,
                    color: Colors.white.withOpacity(0.9),
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          // Recommendations
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Recommendations',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...recommendations.map((rec) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: riskColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rec,
                        style: GoogleFonts.beVietnamPro(
                          fontSize: 13,
                          color: AppTheme.onSurface,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _restart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Text(
                'Retake Assessment',
                style: GoogleFonts.beVietnamPro(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 80),
        ],
      ),
    );
  }
}