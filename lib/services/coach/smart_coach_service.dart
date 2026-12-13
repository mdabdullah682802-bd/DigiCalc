/// Optional abstraction layer for future AI-backed digital wellbeing coaching.
abstract class InsightAdvisor {
  List<String> generateInsights({
    required int todayScreenMinutes,
    required int weeklyAvgScreenMinutes,
    required int socialMediaMinutes,
    required int weeklyAvgSocialMinutes,
    required int studyMinutesToday,
    required int studyGoalMinutes,
    required int focusMinutesToday,
  });
}

class StudyLifeBalanceSummary {
  const StudyLifeBalanceSummary({
    required this.studyMinutes,
    required this.focusMinutes,
    required this.screenMinutes,
    required this.breakMinutes,
  });

  final int studyMinutes;
  final int focusMinutes;
  final int screenMinutes;
  final int breakMinutes;

  int get totalMinutes =>
      studyMinutes + focusMinutes + screenMinutes + breakMinutes;

  double get productiveRatio {
    if (totalMinutes == 0) return 0;
    return (studyMinutes + focusMinutes) / totalMinutes;
  }
}

class WeeklyPersonalReview {
  const WeeklyPersonalReview({
    required this.totalScreenHours,
    required this.studyHours,
    required this.focusHours,
    required this.goalCompletionPercent,
    required this.habitCompletionPercent,
    required this.improvements,
    required this.suggestedNextWeekGoals,
  });

  final double totalScreenHours;
  final double studyHours;
  final double focusHours;
  final int goalCompletionPercent;
  final int habitCompletionPercent;
  final List<String> improvements;
  final List<String> suggestedNextWeekGoals;
}

/// Rule-based Smart Digital Coach for Phase 6.
class SmartCoachService implements InsightAdvisor {
  const SmartCoachService();

  @override
  List<String> generateInsights({
    required int todayScreenMinutes,
    required int weeklyAvgScreenMinutes,
    required int socialMediaMinutes,
    required int weeklyAvgSocialMinutes,
    required int studyMinutesToday,
    required int studyGoalMinutes,
    required int focusMinutesToday,
  }) {
    final insights = <String>[];

    final socialDiff = socialMediaMinutes - weeklyAvgSocialMinutes;
    if (socialDiff > 10) {
      insights.add(
        'You used social media $socialDiff minutes more than your weekly average.',
      );
    } else if (socialDiff < -10) {
      insights.add(
        'Great discipline: social media usage is ${socialDiff.abs()} minutes below your weekly average.',
      );
    }

    if (studyGoalMinutes > 0) {
      final pct = ((studyMinutesToday / studyGoalMinutes) * 100).round();
      insights.add('Your study goal is ${pct.clamp(0, 100)}% complete.');
    }

    if (focusMinutesToday >= 60) {
      insights.add(
        'You completed ${focusMinutesToday}m of deep focus today—keep protecting your peak hours.',
      );
    } else {
      insights.add(
        'Start one 25-minute Pomodoro block to boost today\'s productivity score.',
      );
    }

    if (todayScreenMinutes > weeklyAvgScreenMinutes + 30) {
      insights.add(
        'Total screen time is trending above your weekly average; consider a 1-hour Digital Detox.',
      );
    }

    return insights;
  }

  WeeklyPersonalReview buildWeeklyReview({
    required double totalScreenHours,
    required double studyHours,
    required double focusHours,
    required int goalCompletionPercent,
    required int habitCompletionPercent,
  }) {
    final improvements = <String>[];
    final nextGoals = <String>[];

    if (studyHours >= 10) {
      improvements.add('Consistent study cadence (${studyHours.toStringAsFixed(1)}h).');
    } else {
      nextGoals.add('Increase weekly study target to ${(studyHours + 2).toStringAsFixed(0)}h.');
    }

    if (habitCompletionPercent >= 75) {
      improvements.add('Strong habit consistency at $habitCompletionPercent%.');
    } else {
      nextGoals.add('Aim for 80%+ daily habit completion next week.');
    }

    nextGoals.add(
      'Cap daily screen time under ${(totalScreenHours / 7).clamp(1.5, 4.0).toStringAsFixed(1)}h/day.',
    );

    return WeeklyPersonalReview(
      totalScreenHours: totalScreenHours,
      studyHours: studyHours,
      focusHours: focusHours,
      goalCompletionPercent: goalCompletionPercent,
      habitCompletionPercent: habitCompletionPercent,
      improvements: improvements,
      suggestedNextWeekGoals: nextGoals,
    );
  }
}
