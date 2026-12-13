import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/demo_data_badge.dart';
import '../../../data/models/wellbeing_demo_data.dart';
import '../../../services/reports/report_export_service.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final ReportExportService _exportService = const ReportExportService();
  String _range = 'Weekly';
  bool _exporting = false;
  final List<String> _history = [
    'Weekly Wellbeing Report · Dec 7 – Dec 13 (Demo)',
  ];

  List<ReportRow> _buildRows() {
    return WellbeingDemoData.topApps
        .map(
          (app) => ReportRow(
            label: app.name,
            category: app.category,
            minutes: app.minutes,
            isDemoData: true,
          ),
        )
        .toList();
  }

  Future<void> _exportAndShare(String format) async {
    setState(() => _exporting = true);
    try {
      final rows = _buildRows();
      final file = format == 'PDF'
          ? await _exportService.exportPdf(rangeTitle: _range, rows: rows)
          : await _exportService.exportCsv(rangeTitle: _range, rows: rows);
      await _exportService.shareFile(
        file,
        subject: 'DigiCalc $_range Report ($format)',
      );
      if (mounted) {
        setState(() {
          _history.insert(0, '$_range $format · ${file.path.split('/').last}');
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _exporting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports & Export'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Center(child: DemoDataBadge()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select Report Range', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  children: ['Daily', 'Weekly', 'Monthly', 'Custom'].map((r) {
                    return ChoiceChip(
                      label: Text(r),
                      selected: _range == r,
                      onSelected: (_) => setState(() => _range = r),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Export PDF',
                        icon: Icons.picture_as_pdf_outlined,
                        isLoading: _exporting,
                        onPressed: () => _exportAndShare('PDF'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: AppButton(
                        label: 'Export CSV',
                        variant: AppButtonVariant.secondary,
                        icon: Icons.table_chart_outlined,
                        isLoading: _exporting,
                        onPressed: () => _exportAndShare('CSV'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Report History', style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          ..._history.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: AppCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.description_outlined,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: Text(item)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
