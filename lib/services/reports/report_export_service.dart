import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/utils/date_time_utils.dart';

class ReportRow {
  const ReportRow({
    required this.label,
    required this.category,
    required this.minutes,
    required this.isDemoData,
  });

  final String label;
  final String category;
  final int minutes;
  final bool isDemoData;
}

/// Generates real PDF and CSV digital wellbeing reports and shares them.
class ReportExportService {
  const ReportExportService();

  String buildCsvContent({
    required String rangeTitle,
    required List<ReportRow> rows,
  }) {
    final matrix = <List<dynamic>>[
      ['DigiCalc Report', rangeTitle, DateTime.now().toIso8601String()],
      ['Item', 'Category', 'Duration (min)', 'Formatted', 'Data Source'],
      ...rows.map(
        (r) => [
          r.label,
          r.category,
          r.minutes,
          DateTimeUtils.formatDurationMinutes(r.minutes),
          r.isDemoData ? 'Demo Data' : 'Device / User Data',
        ],
      ),
    ];
    return const ListToCsvConverter().convert(matrix);
  }

  Future<File> exportCsv({
    required String rangeTitle,
    required List<ReportRow> rows,
  }) async {
    final csvData = buildCsvContent(rangeTitle: rangeTitle, rows: rows);
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/digicalc_${rangeTitle.toLowerCase()}_report.csv',
    );
    return file.writeAsString(csvData);
  }

  Future<File> exportPdf({
    required String rangeTitle,
    required List<ReportRow> rows,
  }) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'DigiCalc — $rangeTitle Wellbeing Report',
              style: pw.TextStyle(
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Text('Generated: ${DateTimeUtils.formatFullDate(DateTime.now())}'),
            pw.SizedBox(height: 16),
            pw.TableHelper.fromTextArray(
              headers: ['Item', 'Category', 'Duration', 'Source'],
              data: rows
                  .map(
                    (r) => [
                      r.label,
                      r.category,
                      DateTimeUtils.formatDurationMinutes(r.minutes),
                      r.isDemoData ? 'Demo Data' : 'Live',
                    ],
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/digicalc_${rangeTitle.toLowerCase()}_report.pdf',
    );
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  Future<void> shareFile(File file, {String? subject}) async {
    await Share.shareXFiles([XFile(file.path)], subject: subject);
  }
}
