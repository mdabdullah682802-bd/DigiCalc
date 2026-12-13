import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  String _view = 'Daily';
  final List<_PlanItem> _plans = [
    _PlanItem(
      subject: 'Algorithms',
      topic: 'Dynamic Programming · Ch. 6',
      time: '04:00 PM – 05:15 PM',
      done: false,
    ),
    _PlanItem(
      subject: 'Linear Algebra',
      topic: 'Eigenvalues Revision',
      time: '07:00 PM – 08:00 PM',
      done: true,
    ),
  ];

  void _addPlanDialog() {
    final subjectCtrl = TextEditingController();
    final topicCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Study Plan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: subjectCtrl,
              decoration: const InputDecoration(labelText: 'Subject'),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: topicCtrl,
              decoration: const InputDecoration(labelText: 'Topic / Chapter'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (subjectCtrl.text.trim().isEmpty) return;
              setState(() {
                _plans.insert(
                  0,
                  _PlanItem(
                    subject: subjectCtrl.text.trim(),
                    topic: topicCtrl.text.trim().isEmpty
                        ? 'General Review'
                        : topicCtrl.text.trim(),
                    time: 'Scheduled Today',
                    done: false,
                  ),
                );
              });
              Navigator.of(context).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Study Planner')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addPlanDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Plan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'Daily', label: Text('Daily')),
              ButtonSegment(value: 'Weekly', label: Text('Weekly')),
              ButtonSegment(value: 'Monthly', label: Text('Monthly')),
            ],
            selected: {_view},
            onSelectionChanged: (v) => setState(() => _view = v.first),
          ),
          const SizedBox(height: AppSpacing.md),
          ..._plans.map(
            (plan) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AppCard(
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: plan.done,
                  onChanged: (v) => setState(() => plan.done = v ?? false),
                  title: Text('${plan.subject} · ${plan.topic}'),
                  subtitle: Text(plan.time),
                  secondary: const Icon(
                    Icons.schedule_rounded,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanItem {
  _PlanItem({
    required this.subject,
    required this.topic,
    required this.time,
    required this.done,
  });

  final String subject;
  final String topic;
  final String time;
  bool done;
}
