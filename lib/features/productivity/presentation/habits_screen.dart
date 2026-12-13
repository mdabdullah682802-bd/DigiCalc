import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../data/models/habit_item.dart';
import '../../authentication/application/auth_controller.dart';

class HabitsScreen extends ConsumerStatefulWidget {
  const HabitsScreen({super.key});

  @override
  ConsumerState<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends ConsumerState<HabitsScreen> {
  List<HabitItem> _habits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHabits();
  }

  Future<void> _loadHabits() async {
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null) {
      setState(() => _loading = false);
      return;
    }
    final items =
        await ref.read(productivityRepositoryProvider).getHabits(userId);
    if (!mounted) return;
    setState(() {
      _habits = items;
      _loading = false;
    });
  }

  void _addHabit() {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Habit'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Habit name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final text = controller.text.trim();
              final userId = ref.read(authControllerProvider).user?.id;
              if (text.isEmpty || userId == null) return;
              await ref.read(productivityRepositoryProvider).createHabit(
                    userId: userId,
                    name: text,
                  );
              if (context.mounted) Navigator.of(context).pop();
              await _loadHabits();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Habit Tracker')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addHabit,
        icon: const Icon(Icons.add),
        label: const Text('New Habit'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _habits.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.repeat_rounded,
                  title: 'No Habits Yet',
                  message: 'Create a daily habit to start building streaks.',
                  actionLabel: 'New Habit',
                  onAction: _addHabit,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _habits.length,
                  itemBuilder: (context, index) {
                    final habit = _habits[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: AppCard(
                        child: Row(
                          children: [
                            Checkbox(
                              value: habit.completedToday,
                              onChanged: (_) async {
                                await ref
                                    .read(productivityRepositoryProvider)
                                    .toggleHabitToday(habit);
                                await _loadHabits();
                              },
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    habit.name,
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                  ),
                                  Text(
                                    'Current streak: ${habit.streak} days',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.local_fire_department_rounded,
                              color: AppColors.warning,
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
