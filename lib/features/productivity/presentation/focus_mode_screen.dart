import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';

enum FocusPreset { pomodoro, deepWork, shortBreak, longBreak }

class FocusModeScreen extends StatefulWidget {
  const FocusModeScreen({super.key});

  @override
  State<FocusModeScreen> createState() => _FocusModeScreenState();
}

class _FocusModeScreenState extends State<FocusModeScreen> {
  FocusPreset _preset = FocusPreset.pomodoro;
  Timer? _timer;
  int _remainingSeconds = 25 * 60;
  int _totalSeconds = 25 * 60;
  bool _isRunning = false;
  int _distractions = 0;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _timer?.cancel();
    _notesController.dispose();
    super.dispose();
  }

  void _selectPreset(FocusPreset preset) {
    _timer?.cancel();
    final minutes = switch (preset) {
      FocusPreset.pomodoro => 25,
      FocusPreset.deepWork => 50,
      FocusPreset.shortBreak => 5,
      FocusPreset.longBreak => 15,
    };
    setState(() {
      _preset = preset;
      _isRunning = false;
      _totalSeconds = minutes * 60;
      _remainingSeconds = _totalSeconds;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }

    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 1) {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
          _isRunning = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Focus session complete! +25 XP')),
          );
        }
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds = _totalSeconds;
      _distractions = 0;
    });
  }

  String _formatClock(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress =
        _totalSeconds == 0 ? 0.0 : 1.0 - (_remainingSeconds / _totalSeconds);

    return Scaffold(
      appBar: AppBar(title: const Text('Focus Mode')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              ChoiceChip(
                label: const Text('Pomodoro 25m'),
                selected: _preset == FocusPreset.pomodoro,
                onSelected: (_) => _selectPreset(FocusPreset.pomodoro),
              ),
              ChoiceChip(
                label: const Text('Deep Work 50m'),
                selected: _preset == FocusPreset.deepWork,
                onSelected: (_) => _selectPreset(FocusPreset.deepWork),
              ),
              ChoiceChip(
                label: const Text('Short Break 5m'),
                selected: _preset == FocusPreset.shortBreak,
                onSelected: (_) => _selectPreset(FocusPreset.shortBreak),
              ),
              ChoiceChip(
                label: const Text('Long Break 15m'),
                selected: _preset == FocusPreset.longBreak,
                onSelected: (_) => _selectPreset(FocusPreset.longBreak),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: SizedBox(
              height: 220,
              width: 220,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: progress.clamp(0.0, 1.0),
                    strokeWidth: 12,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColors.primary,
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _formatClock(_remainingSeconds),
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontSize: 42,
                          ),
                        ),
                        Text(
                          _isRunning ? 'Focusing...' : 'Paused / Ready',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: _isRunning ? 'Pause' : 'Start Focus',
                  icon: _isRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  onPressed: _toggleTimer,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppButton(
                  label: 'Reset',
                  variant: AppButtonVariant.outlined,
                  icon: Icons.stop_rounded,
                  onPressed: _stopTimer,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Distraction Counter',
                      style: theme.textTheme.titleMedium,
                    ),
                    Text(
                      'Log temptations you resisted: $_distractions',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: () => setState(() => _distractions++),
                  icon: const Icon(Icons.add),
                  label: const Text('Log'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _notesController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Session Goal / Notes',
              hintText: 'What do you want to finish in this block?',
            ),
          ),
        ],
      ),
    );
  }
}
