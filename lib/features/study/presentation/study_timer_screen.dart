import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';

class StudyTimerScreen extends StatefulWidget {
  const StudyTimerScreen({super.key});

  @override
  State<StudyTimerScreen> createState() => _StudyTimerScreenState();
}

class _StudyTimerScreenState extends State<StudyTimerScreen> {
  String _selectedSubject = 'Algorithms';
  bool _isPomodoro = true;
  bool _isRunning = false;
  int _seconds = 25 * 60;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
      return;
    }
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_isPomodoro) {
        if (_seconds <= 1) {
          t.cancel();
          setState(() {
            _seconds = 0;
            _isRunning = false;
          });
        } else {
          setState(() => _seconds--);
        }
      } else {
        setState(() => _seconds++);
      }
    });
  }

  void _switchMode(bool pomodoro) {
    _timer?.cancel();
    setState(() {
      _isPomodoro = pomodoro;
      _isRunning = false;
      _seconds = pomodoro ? 25 * 60 : 0;
    });
  }

  String _format(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final rem = (s % 60).toString().padLeft(2, '0');
    return '$m:$rem';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Study Timer')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Pomodoro (25m)')),
              ButtonSegment(value: false, label: Text('Stopwatch')),
            ],
            selected: {_isPomodoro},
            onSelectionChanged: (v) => _switchMode(v.first),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            value: _selectedSubject,
            decoration: const InputDecoration(labelText: 'Active Subject'),
            items: const [
              DropdownMenuItem(value: 'Algorithms', child: Text('Algorithms')),
              DropdownMenuItem(
                value: 'Linear Algebra',
                child: Text('Linear Algebra'),
              ),
              DropdownMenuItem(value: 'Physics', child: Text('Physics')),
            ],
            onChanged: (v) =>
                setState(() => _selectedSubject = v ?? 'Algorithms'),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Column(
              children: [
                Text(
                  _selectedSubject,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  _format(_seconds),
                  style: theme.textTheme.displaySmall?.copyWith(fontSize: 48),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: _isRunning ? 'Pause' : 'Start Study',
                        icon: _isRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        onPressed: _toggle,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        label: 'Reset',
                        variant: AppButtonVariant.outlined,
                        onPressed: () => _switchMode(_isPomodoro),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
