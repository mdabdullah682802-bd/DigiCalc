import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';

class AppearanceSettingsScreen extends ConsumerStatefulWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  ConsumerState<AppearanceSettingsScreen> createState() =>
      _AppearanceSettingsScreenState();
}

class _AppearanceSettingsScreenState
    extends ConsumerState<AppearanceSettingsScreen> {
  bool _compactLayout = false;
  bool _reduceAnimations = false;
  double _fontScale = 1.0;

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Theme Mode', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('System')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {themeMode},
              onSelectionChanged: (sel) async {
                final next = sel.first;
                ref.read(themeModeProvider.notifier).state = next;
                await ref.read(settingsRepositoryProvider).setThemeMode(next);
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Font Size (${(_fontScale * 100).round()}%)',
                  style: theme.textTheme.titleMedium,
                ),
                Slider(
                  value: _fontScale,
                  min: 0.85,
                  max: 1.25,
                  divisions: 4,
                  onChanged: (v) => setState(() => _fontScale = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Compact Layout'),
                  value: _compactLayout,
                  onChanged: (v) => setState(() => _compactLayout = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reduce Animations'),
                  value: _reduceAnimations,
                  onChanged: (v) => setState(() => _reduceAnimations = v),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
