import 'package:flutter/material.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final Map<String, bool> _toggles = {
    'Screen time alerts': true,
    'Daily usage reminders': true,
    'Study reminders': true,
    'Focus reminders': true,
    'Task & habit reminders': true,
    'Weekly personal review': true,
    'Achievement notifications': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: _toggles.entries.map((entry) {
                return SwitchListTile(
                  title: Text(entry.key),
                  value: entry.value,
                  onChanged: (v) => setState(() => _toggles[entry.key] = v),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
