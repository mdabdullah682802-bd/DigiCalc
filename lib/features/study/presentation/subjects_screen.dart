import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/progress_stat_bar.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final List<_SubjectItem> _subjects = [
    _SubjectItem(
      name: 'Algorithms & Data Structures',
      chaptersDone: 6,
      totalChapters: 10,
      color: AppColors.primary,
    ),
    _SubjectItem(
      name: 'Linear Algebra',
      chaptersDone: 5,
      totalChapters: 8,
      color: AppColors.success,
    ),
    _SubjectItem(
      name: 'Operating Systems',
      chaptersDone: 3,
      totalChapters: 9,
      color: AppColors.accentDark,
    ),
  ];

  void _addSubjectDialog() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Subject'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Subject name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isEmpty) return;
              setState(() {
                _subjects.add(
                  _SubjectItem(
                    name: text,
                    chaptersDone: 0,
                    totalChapters: 8,
                    color: AppColors.primary,
                  ),
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subject Management')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSubjectDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: _subjects.length,
        itemBuilder: (context, index) {
          final subject = _subjects[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subject.name,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.error,
                        ),
                        onPressed: () =>
                            setState(() => _subjects.removeAt(index)),
                      ),
                    ],
                  ),
                  ProgressStatBar(
                    label: 'Chapters Completed',
                    valueLabel:
                        '${subject.chaptersDone}/${subject.totalChapters}',
                    progress: subject.chaptersDone / subject.totalChapters,
                    color: subject.color,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SubjectItem {
  _SubjectItem({
    required this.name,
    required this.chaptersDone,
    required this.totalChapters,
    required this.color,
  });

  final String name;
  final int chaptersDone;
  final int totalChapters;
  final Color color;
}
