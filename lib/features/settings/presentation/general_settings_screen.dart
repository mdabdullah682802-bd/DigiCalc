import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_card.dart';

class GeneralSettingsScreen extends StatefulWidget {
  const GeneralSettingsScreen({super.key});

  @override
  State<GeneralSettingsScreen> createState() => _GeneralSettingsScreenState();
}

class _GeneralSettingsScreenState extends State<GeneralSettingsScreen> {
  String _language = 'en';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('General & About')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text('Language', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          AppCard(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'en', label: Text('English')),
                ButtonSegment(value: 'bn', label: Text('বাংলা (Bangla)')),
              ],
              selected: {_language},
              onSelectionChanged: (sel) {
                setState(() => _language = sel.first);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      _language == 'en'
                          ? 'Language set to English.'
                          : 'ভাষা বাংলা নির্ধারণ করা হয়েছে।',
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.help_outline_rounded),
                  title: Text('Help Center & FAQ'),
                  subtitle: Text('Guides for Usage Access, Focus, and Study'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.gavel_outlined),
                  title: Text('Terms & Privacy Policy'),
                  subtitle: Text('Offline-first & user-owned data'),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text('About DigiCalc'),
                  subtitle: Text('Version ${AppConstants.appVersion}'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
