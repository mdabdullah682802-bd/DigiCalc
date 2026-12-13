import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';

class StudyToolsScreen extends StatefulWidget {
  const StudyToolsScreen({super.key});

  @override
  State<StudyToolsScreen> createState() => _StudyToolsScreenState();
}

class _StudyToolsScreenState extends State<StudyToolsScreen> {
  int _cardIndex = 0;
  bool _showAnswer = false;

  static const List<(String, String)> _flashcards = [
    (
      'What is the time complexity of Binary Search?',
      'O(log n) on a sorted array.',
    ),
    (
      'What does ACID stand for in databases?',
      'Atomicity, Consistency, Isolation, Durability.',
    ),
    (
      'What is the Pomodoro technique interval?',
      '25 minutes focused work followed by a 5-minute break.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = _flashcards[_cardIndex];

    return Scaffold(
      appBar: AppBar(title: const Text('Study Tools & Flashcards')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            onTap: () => setState(() => _showAnswer = !_showAnswer),
            backgroundColor: AppColors.primary.withValues(alpha: 0.08),
            child: SizedBox(
              height: 190,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _showAnswer ? 'Answer' : 'Question (${_cardIndex + 1}/${_flashcards.length})',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    _showAnswer ? card.$2 : card.$1,
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Tap card to flip',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: 'Previous',
                  variant: AppButtonVariant.outlined,
                  onPressed: () => setState(() {
                    _showAnswer = false;
                    _cardIndex =
                        (_cardIndex - 1 + _flashcards.length) % _flashcards.length;
                  }),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Next Card',
                  onPressed: () => setState(() {
                    _showAnswer = false;
                    _cardIndex = (_cardIndex + 1) % _flashcards.length;
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
