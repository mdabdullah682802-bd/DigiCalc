import 'package:digicalc/services/coach/smart_coach_service.dart';
import 'package:digicalc/services/permissions/permission_service.dart';
import 'package:digicalc/services/reports/report_export_service.dart';
import 'package:digicalc/services/screen_time/android_usage_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SmartCoachService', () {
    const coach = SmartCoachService();

    test('detects social media overuse and study goal progress', () {
      final insights = coach.generateInsights(
        todayScreenMinutes: 210,
        weeklyAvgScreenMinutes: 160,
        socialMediaMinutes: 95,
        weeklyAvgSocialMinutes: 60,
        studyMinutesToday: 96,
        studyGoalMinutes: 120,
        focusMinutesToday: 75,
      );

      expect(
        insights.any((i) => i.contains('35 minutes more than your weekly average')),
        isTrue,
      );
      expect(
        insights.any((i) => i.contains('80% complete')),
        isTrue,
      );
    });

    test('computes StudyLifeBalanceSummary productive ratio', () {
      const balance = StudyLifeBalanceSummary(
        studyMinutes: 60,
        focusMinutes: 60,
        screenMinutes: 80,
        breakMinutes: 40,
      );
      expect(balance.totalMinutes, 240);
      expect(balance.productiveRatio, 0.5);
    });

    test('builds WeeklyPersonalReview with actionable goals', () {
      final review = coach.buildWeeklyReview(
        totalScreenHours: 21,
        studyHours: 12,
        focusHours: 8,
        goalCompletionPercent: 82,
        habitCompletionPercent: 80,
      );

      expect(review.improvements, isNotEmpty);
      expect(review.suggestedNextWeekGoals, isNotEmpty);
    });
  });

  group('ReportExportService', () {
    test('builds valid CSV content with Demo Data attribution', () {
      const service = ReportExportService();
      final csv = service.buildCsvContent(
        rangeTitle: 'Weekly',
        rows: const [
          ReportRow(
            label: 'YouTube',
            category: 'Entertainment',
            minutes: 45,
            isDemoData: true,
          ),
        ],
      );

      expect(csv, contains('DigiCalc Report,Weekly'));
      expect(csv, contains('YouTube,Entertainment,45,45m,Demo Data'));
    });
  });

  group('Native Platform Channels Fallback', () {
    test('AndroidUsageService & PermissionService degrade gracefully without plugin', () async {
      final usage = AndroidUsageService();
      final perms = PermissionService();

      expect(await usage.hasUsagePermission(), isFalse);
      expect(await usage.getTodayAppUsage(), isEmpty);

      final snapshot = await perms.checkAll();
      expect(snapshot.usageAccessGranted, isFalse);
      expect(snapshot.notificationsGranted, isFalse);
    });
  });
}
