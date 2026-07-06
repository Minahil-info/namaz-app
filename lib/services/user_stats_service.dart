import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

class UserStatsService {
  static Future<Map<String, dynamic>> getTodaysStats() async {
    try {
      final box = Hive.box('userStats');

      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final todayKey = 'stats_$today';

      if (!box.containsKey(todayKey)) {
        /// Initialize today's stats
        final stats = {
          'prayersCompleted': 0,
          'duasCompleted': 0,
          'quranTime': 0,
          'lastUpdated': DateTime.now().millisecondsSinceEpoch,
        };

        box.put(todayKey, stats);

        /// ---- STREAK LOGIC (INT SAFE) ----
        final lastDateMillis = box.get('lastActivityDate');
        DateTime? lastDate;

        if (lastDateMillis != null && lastDateMillis is int) {
          lastDate = DateTime.fromMillisecondsSinceEpoch(lastDateMillis);
        }

        final todayDate = DateTime.now();
        final yesterday =
            DateTime(todayDate.year, todayDate.month, todayDate.day - 1);

        if (lastDate != null &&
            lastDate.year == yesterday.year &&
            lastDate.month == yesterday.month &&
            lastDate.day == yesterday.day) {
          /// Consecutive day
          final currentStreak = box.get('dailyStreak', defaultValue: 0);
          box.put('dailyStreak', currentStreak + 1);
        } else {
          /// New or broken streak
          box.put('dailyStreak', 1);
        }

        /// Save today's activity date
        box.put(
          'lastActivityDate',
          DateTime.now().millisecondsSinceEpoch,
        );
      }

      return Map<String, dynamic>.from(box.get(todayKey));
    } catch (e) {
      print('Error getting stats: $e');
      return {
        'prayersCompleted': 0,
        'duasCompleted': 0,
        'quranTime': 0,
      };
    }
  }

  static Future<void> updatePrayerCompleted() async {
    final stats = await getTodaysStats();
    stats['prayersCompleted'] = (stats['prayersCompleted'] as int) + 1;
    await _saveStats(stats);
  }

  static Future<void> updateDuaCompleted() async {
    final stats = await getTodaysStats();
    stats['duasCompleted'] = (stats['duasCompleted'] as int) + 1;
    await _saveStats(stats);
  }

  static Future<void> updateQuranTime(int minutes) async {
    final stats = await getTodaysStats();
    stats['quranTime'] = (stats['quranTime'] as int) + minutes;
    await _saveStats(stats);
  }

  static Future<void> _saveStats(Map<String, dynamic> stats) async {
    final box = Hive.box('userStats');
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final todayKey = 'stats_$today';

    stats['lastUpdated'] = DateTime.now().millisecondsSinceEpoch;
    box.put(todayKey, stats);

    /// update last activity
    box.put(
      'lastActivityDate',
      DateTime.now().millisecondsSinceEpoch,
    );
  }
}
