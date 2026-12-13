import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';

class ExamsAssignmentsScreen extends StatefulWidget {
  const ExamsAssignmentsScreen({super.key});

  @override
  State<ExamsAssignmentsScreen> createState() => _ExamsAssignmentsScreenState();
}

class _ExamsAssignmentsScreenState extends State<ExamsAssignmentsScreen> {
  final List<_DeadlineItem> _items = [
    _DeadlineItem(
      title: 'Algorithms Midterm Exam',
      type: 'Exam',
      daysLeft: 6,
      completed: false,
    ),
    _DeadlineItem(
      title: 'OS Lab Assignment #3',
      type: 'Assignment',
      daysLeft: 2,
      completed: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Exams & Assignments')),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: item.completed,
                onChanged: (v) =>
                    setState(() => item.completed = v ?? false),
                title: Text(item.title),
                subtitle: Text('${item.type} · ${item.daysLeft} days left'),
                secondary: Icon(
                  item.type == 'Exam'
                      ? Icons.quiz_outlined
                      : Icons.assignment_outlined,
                  color: item.daysLeft <= 3
                      ? AppColors.error
                      : AppColors.primary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DeadlineItem {
  _DeadlineItem({
    required this.title,
    required this.type,
    required this.daysLeft,
    required this.completed,
  });

  final String title;
  final String type;
  final int daysLeft;
  bool completed;
}
