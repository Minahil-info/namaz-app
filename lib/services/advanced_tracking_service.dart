import 'package:hive/hive.dart';
import 'package:deen_connect/data/models/tracking_model.dart';

class AdvancedTrackingService {
  static final AdvancedTrackingService _instance =
      AdvancedTrackingService._internal();
  factory AdvancedTrackingService() => _instance;
  AdvancedTrackingService._internal();

  late Box<DailyTracking> _dailyTrackingBox;
  late Box<WeeklySummary> _weeklySummaryBox;
  late Box<MonthlyGoal> _monthlyGoalBox;

  Future<void> init() async {
    _dailyTrackingBox = await Hive.openBox<DailyTracking>('dailyTracking');
    _weeklySummaryBox = await Hive.openBox<WeeklySummary>('weeklySummary');
    _monthlyGoalBox = await Hive.openBox<MonthlyGoal>('monthlyGoal');
  }

  // Daily Tracking Methods
  Future<DailyTracking> getTodayTracking() async {
    final today = DateTime.now();
    final todayId = '${today.year}-${today.month}-${today.day}';

    if (_dailyTrackingBox.containsKey(todayId)) {
      return _dailyTrackingBox.get(todayId)!;
    } else {
      final newTracking = DailyTracking.today();
      await _dailyTrackingBox.put(todayId, newTracking);
      return newTracking;
    }
  }

  Future<void> updatePrayer(String prayerName, bool completed) async {
    final tracking = await getTodayTracking();
    tracking.prayers[prayerName] = completed;
    tracking.updatedAt = DateTime.now();
    await tracking.save();
    await _updateWeeklySummary();
  }

  Future<void> updateQuranTime(int minutes) async {
    final tracking = await getTodayTracking();
    tracking.quranTime = minutes;
    tracking.updatedAt = DateTime.now();
    await tracking.save();
    await _updateWeeklySummary();
  }

  Future<void> updateDua(String duaName, int count) async {
    final tracking = await getTodayTracking();
    tracking.duas[duaName] = count;
    tracking.updatedAt = DateTime.now();
    await tracking.save();
    await _updateWeeklySummary();
  }

  Future<void> updateTasbeehCount(int count) async {
    final tracking = await getTodayTracking();
    tracking.tasbeehCount = count;
    tracking.updatedAt = DateTime.now();
    await tracking.save();
    await _updateWeeklySummary();
  }

  Future<void> updateMood(double rating) async {
    final tracking = await getTodayTracking();
    tracking.moodRating = rating;
    tracking.updatedAt = DateTime.now();
    await tracking.save();
    await _updateWeeklySummary();
  }

  Future<void> addExtraActivity(String activity, dynamic value) async {
    final tracking = await getTodayTracking();
    tracking.extraActivities[activity] = value;
    tracking.updatedAt = DateTime.now();
    await tracking.save();
  }

  Future<List<DailyTracking>> getLastNDays(int n) async {
    final allKeys = _dailyTrackingBox.keys.toList();
    final List<DailyTracking> result = [];

    for (int i = 0; i < n && i < allKeys.length; i++) {
      final tracking = _dailyTrackingBox.get(allKeys[i]);
      if (tracking != null) {
        result.add(tracking);
      }
    }

    return result;
  }

  // Weekly Summary Methods
  Future<void> _updateWeeklySummary() async {
    final now = DateTime.now();
    final weekNumber = _getWeekNumber(now);
    final weekId = '${now.year}-W$weekNumber';

    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final last7Days = await getLastNDays(7);

    int totalPrayers = 0;
    int completedPrayers = 0;
    int totalQuranTime = 0;
    int totalDuaCount = 0;
    int totalTasbeehCount = 0;
    double totalMood = 0;
    int daysWithMood = 0;

    for (final day in last7Days) {
      totalPrayers += day.totalPrayers;
      completedPrayers += day.completedPrayers;
      totalQuranTime += day.quranTime;
      totalDuaCount += day.totalDuaCount;
      totalTasbeehCount += day.tasbeehCount;
      if (day.moodRating > 0) {
        totalMood += day.moodRating;
        daysWithMood++;
      }
    }

    final averageMood = daysWithMood > 0 ? totalMood / daysWithMood : 3.0;

    final summary = WeeklySummary(
      id: weekId,
      startDate: startOfWeek,
      endDate: endOfWeek,
      totalPrayers: totalPrayers,
      completedPrayers: completedPrayers,
      totalQuranTime: totalQuranTime,
      totalDuaCount: totalDuaCount,
      totalTasbeehCount: totalTasbeehCount,
      averageMood: averageMood,
      streakDays: await _calculateCurrentStreak(),
    );

    await _weeklySummaryBox.put(weekId, summary);
  }

  Future<int> _calculateCurrentStreak() async {
    final allKeys = _dailyTrackingBox.keys.toList().cast<String>();
    allKeys.sort((a, b) => b.compareTo(a));

    int streak = 0;
    DateTime previousDate = DateTime.now();

    for (final key in allKeys) {
      final tracking = _dailyTrackingBox.get(key);
      if (tracking != null && tracking.completedPrayers >= 3) {
        final diff = previousDate.difference(tracking.date).inDays;

        if (streak == 0 || diff == 1) {
          streak++;
          previousDate = tracking.date;
        } else {
          break;
        }
      } else {
        break;
      }
    }

    return streak;
  }

  Future<WeeklySummary?> getCurrentWeekSummary() async {
    final now = DateTime.now();
    final weekNumber = _getWeekNumber(now);
    final weekId = '${now.year}-W$weekNumber';

    return _weeklySummaryBox.get(weekId);
  }

  // Monthly Goals Methods
  Future<MonthlyGoal> getCurrentMonthGoal() async {
    final now = DateTime.now();
    final monthId = '${now.year}-${now.month.toString().padLeft(2, '0')}';

    if (_monthlyGoalBox.containsKey(monthId)) {
      return _monthlyGoalBox.get(monthId)!;
    } else {
      final newGoal = MonthlyGoal(id: monthId);
      await _monthlyGoalBox.put(monthId, newGoal);
      return newGoal;
    }
  }

  Future<void> updateMonthlyGoal(MonthlyGoal goal) async {
    await _monthlyGoalBox.put(goal.id, goal);
  }

  Future<Map<String, dynamic>> getMonthlyProgress() async {
    final goal = await getCurrentMonthGoal();
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final currentDay = now.day;

    final allKeys = _dailyTrackingBox.keys
        .toList()
        .cast<String>()
        .where((key) => key
            .startsWith('${now.year}-${now.month.toString().padLeft(2, '0')}'))
        .toList();

    int totalPrayers = 0;
    int completedPrayers = 0;
    int totalQuranTime = 0;
    int totalDuaCount = 0;
    int totalTasbeehCount = 0;

    for (final key in allKeys) {
      final tracking = _dailyTrackingBox.get(key);
      if (tracking != null) {
        totalPrayers += tracking.totalPrayers;
        completedPrayers += tracking.completedPrayers;
        totalQuranTime += tracking.quranTime;
        totalDuaCount += tracking.totalDuaCount;
        totalTasbeehCount += tracking.tasbeehCount;
      }
    }

    return {
      'goal': goal,
      'progress': {
        'prayers': {
          'completed': completedPrayers,
          'target': goal.targetPrayers,
          'percentage': goal.targetPrayers > 0
              ? (completedPrayers / goal.targetPrayers) * 100
              : 0,
        },
        'quran': {
          'completed': totalQuranTime,
          'target': goal.targetQuranTime,
          'percentage': goal.targetQuranTime > 0
              ? (totalQuranTime / goal.targetQuranTime) * 100
              : 0,
        },
        'duas': {
          'completed': totalDuaCount,
          'target': goal.targetDuaCount,
          'percentage': goal.targetDuaCount > 0
              ? (totalDuaCount / goal.targetDuaCount) * 100
              : 0,
        },
        'tasbeeh': {
          'completed': totalTasbeehCount,
          'target': goal.targetTasbeehCount,
          'percentage': goal.targetTasbeehCount > 0
              ? (totalTasbeehCount / goal.targetTasbeehCount) * 100
              : 0,
        },
      },
      'days': {
        'current': currentDay,
        'total': daysInMonth,
        'percentage': (currentDay / daysInMonth) * 100,
      },
    };
  }

  // Analytics Methods
  Future<Map<String, dynamic>> getAnalytics() async {
    final last30Days = await getLastNDays(30);

    if (last30Days.isEmpty) {
      return {
        'totalDays': 0,
        'averagePrayers': 0,
        'averageQuranTime': 0,
        'averageDuaCount': 0,
        'averageTasbeehCount': 0,
        'bestDay': null,
        'consistency': 0,
        'trends': {},
      };
    }

    int totalPrayers = 0;
    int completedPrayers = 0;
    int totalQuranTime = 0;
    int totalDuaCount = 0;
    int totalTasbeehCount = 0;

    DailyTracking? bestDay;
    double bestScore = 0;

    for (final day in last30Days) {
      totalPrayers += day.totalPrayers;
      completedPrayers += day.completedPrayers;
      totalQuranTime += day.quranTime;
      totalDuaCount += day.totalDuaCount;
      totalTasbeehCount += day.tasbeehCount;

      final score = day.overallProgress;
      if (score > bestScore) {
        bestScore = score;
        bestDay = day;
      }
    }

    final consistency = (completedPrayers / (totalPrayers * 0.7)) * 100;

    // Calculate trends
    final half1 = last30Days.take(15).toList();
    final half2 = last30Days.skip(15).take(15).toList();

    double avgProgress1 = 0;
    double avgProgress2 = 0;

    if (half1.isNotEmpty) {
      avgProgress1 =
          half1.map((d) => d.overallProgress).reduce((a, b) => a + b) /
              half1.length;
    }

    if (half2.isNotEmpty) {
      avgProgress2 =
          half2.map((d) => d.overallProgress).reduce((a, b) => a + b) /
              half2.length;
    }

    final trend = avgProgress2 > avgProgress1
        ? 'improving'
        : avgProgress2 < avgProgress1
            ? 'declining'
            : 'stable';

    return {
      'totalDays': last30Days.length,
      'averagePrayers': completedPrayers / last30Days.length,
      'averageQuranTime': totalQuranTime / last30Days.length,
      'averageDuaCount': totalDuaCount / last30Days.length,
      'averageTasbeehCount': totalTasbeehCount / last30Days.length,
      'bestDay': bestDay?.toJson(),
      'consistency': consistency.clamp(0, 100),
      'trends': {
        'trend': trend,
        'progressChange': avgProgress2 - avgProgress1,
        'weeklyAverage': await _getWeeklyAverages(),
      },
    };
  }

  Future<List<Map<String, dynamic>>> _getWeeklyAverages() async {
    final List<Map<String, dynamic>> averages = [];
    final now = DateTime.now();

    for (int i = 0; i < 4; i++) {
      final weekStart =
          now.subtract(Duration(days: (now.weekday - 1) + (i * 7)));
      final weekId = '${weekStart.year}-W${_getWeekNumber(weekStart)}';

      final summary = _weeklySummaryBox.get(weekId);
      if (summary != null) {
        averages.add({
          'week': 'Week ${i + 1}',
          'prayerPercentage': summary.prayerPercentage,
          'averageQuranTime': summary.averageDailyQuranTime,
          'averageMood': summary.averageMood,
        });
      }
    }

    return averages;
  }

  int _getWeekNumber(DateTime date) {
    final firstDay = DateTime(date.year, 1, 1);
    final days = date.difference(firstDay).inDays;
    return ((days + firstDay.weekday) / 7).ceil();
  }

  Future<void> clearAllData() async {
    await _dailyTrackingBox.clear();
    await _weeklySummaryBox.clear();
    await _monthlyGoalBox.clear();
  }
}
