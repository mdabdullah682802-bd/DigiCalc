import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../data/models/task_item.dart';
import '../../authentication/application/auth_controller.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  List<TaskItem> _tasks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    final userId = ref.read(authControllerProvider).user?.id;
    if (userId == null) {
      setState(() => _loading = false);
      return;
    }
    final items = await ref.read(productivityRepositoryProvider).getTasks(userId);
    if (!mounted) return;
    setState(() {
      _tasks = items;
      _loading = false;
    });
  }

  void _addTaskDialog() {
    final controller = TextEditingController();
    String priority = 'Medium';
    String category = 'Productivity';

    showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: const InputDecoration(labelText: 'Task title'),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                value: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: const [
                  DropdownMenuItem(value: 'High', child: Text('High')),
                  DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                  DropdownMenuItem(value: 'Low', child: Text('Low')),
                ],
                onChanged: (v) =>
                    setDialogState(() => priority = v ?? 'Medium'),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(
                    value: 'Productivity',
                    child: Text('Productivity'),
                  ),
                  DropdownMenuItem(value: 'Study', child: Text('Study')),
                  DropdownMenuItem(
                    value: 'Wellbeing',
                    child: Text('Wellbeing'),
                  ),
                ],
                onChanged: (v) =>
                    setDialogState(() => category = v ?? 'Productivity'),
              ),
            ],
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
                await ref.read(productivityRepositoryProvider).createTask(
                      userId: userId,
                      title: text,
                      category: category,
                      priority: priority,
                    );
                if (context.mounted) Navigator.of(context).pop();
                await _loadTasks();
              },
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Manager')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTaskDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
              ? EmptyStateWidget(
                  icon: Icons.task_alt_rounded,
                  title: 'No Tasks Yet',
                  message: 'Add your first task to persist it offline.',
                  actionLabel: 'Add Task',
                  onAction: _addTaskDialog,
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _tasks.length,
                  itemBuilder: (context, index) {
                    final task = _tasks[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: 4,
                        ),
                        child: CheckboxListTile(
                          value: task.isCompleted,
                          onChanged: (_) async {
                            await ref
                                .read(productivityRepositoryProvider)
                                .toggleTask(task);
                            await _loadTasks();
                          },
                          title: Text(
                            task.title,
                            style: TextStyle(
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Text('${task.category} · ${task.priority}'),
                          secondary: IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error,
                            ),
                            onPressed: () async {
                              await ref
                                  .read(productivityRepositoryProvider)
                                  .deleteTask(task.id);
                              await _loadTasks();
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
