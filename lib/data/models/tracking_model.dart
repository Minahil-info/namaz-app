import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class DailyTracking extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  DateTime date;

  @HiveField(2)
  Map<String, bool> prayers;

  @HiveField(3)
  int quranTime; // in minutes

  @HiveField(4)
  Map<String, int> duas;

  @HiveField(5)
  int tasbeehCount;

  @HiveField(6)
  Map<String, dynamic> extraActivities;

  @HiveField(7)
  String notes;

  @HiveField(8)
  double moodRating; // 1.0 to 5.0

  @HiveField(9)
  DateTime updatedAt;

  DailyTracking({
    required this.id,
    required this.date,
    Map<String, bool>? prayers,
    this.quranTime = 0,
    Map<String, int>? duas,
    this.tasbeehCount = 0,
    Map<String, dynamic>? extraActivities,
    this.notes = '',
    this.moodRating = 3.0,
    DateTime? updatedAt,
  })  : prayers = prayers ??
            {
              'fajr': false,
              'dhuhr': false,
              'asr': false,
              'maghrib': false,
              'isha': false,
              'sunrise': false,
              'tahajjud': false,
            },
        duas = duas ?? {},
        extraActivities = extraActivities ?? {},
        updatedAt = updatedAt ?? DateTime.now();

  factory DailyTracking.today() {
    final now = DateTime.now();
    return DailyTracking(
      id: '${now.year}-${now.month}-${now.day}',
      date: DateTime(now.year, now.month, now.day),
    );
  }

  int get completedPrayers => prayers.values.where((p) => p).length;
  int get totalPrayers => prayers.length;
  double get prayerPercentage =>
      totalPrayers > 0 ? (completedPrayers / totalPrayers) * 100 : 0;

  int get totalDuaCount => duas.values.fold(0, (sum, count) => sum + count);

  double get overallProgress {
    const prayerWeight = 0.4;
    const quranWeight = 0.2;
    const duaWeight = 0.2;
    const tasbeehWeight = 0.1;
    const moodWeight = 0.1;

    final prayerScore = prayerPercentage / 100;
    final quranScore = quranTime >= 30 ? 1.0 : quranTime / 30;
    final duaScore = totalDuaCount >= 20 ? 1.0 : totalDuaCount / 20;
    final tasbeehScore = tasbeehCount >= 100 ? 1.0 : tasbeehCount / 100;
    final moodScore = moodRating / 5;

    return (prayerScore * prayerWeight +
        quranScore * quranWeight +
        duaScore * duaWeight +
        tasbeehScore * tasbeehWeight +
        moodScore * moodWeight);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'prayers': prayers,
        'quranTime': quranTime,
        'duas': duas,
        'tasbeehCount': tasbeehCount,
        'extraActivities': extraActivities,
        'notes': notes,
        'moodRating': moodRating,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DailyTracking.fromJson(Map<String, dynamic> json) => DailyTracking(
        id: json['id'],
        date: DateTime.parse(json['date']),
        prayers: Map<String, bool>.from(json['prayers']),
        quranTime: json['quranTime'],
        duas: Map<String, int>.from(json['duas']),
        tasbeehCount: json['tasbeehCount'],
        extraActivities: Map<String, dynamic>.from(json['extraActivities']),
        notes: json['notes'],
        moodRating: json['moodRating'].toDouble(),
        updatedAt: DateTime.parse(json['updatedAt']),
      );
}

@HiveType(typeId: 2)
class WeeklySummary extends HiveObject {
  @HiveField(0)
  String id; // Format: YYYY-WW

  @HiveField(1)
  DateTime startDate;

  @HiveField(2)
  DateTime endDate;

  @HiveField(3)
  int totalPrayers;

  @HiveField(4)
  int completedPrayers;

  @HiveField(5)
  int totalQuranTime; // in minutes

  @HiveField(6)
  int totalDuaCount;

  @HiveField(7)
  int totalTasbeehCount;

  @HiveField(8)
  double averageMood;

  @HiveField(9)
  int streakDays;

  @HiveField(10)
  Map<String, int> activityPattern;

  @HiveField(11)
  DateTime updatedAt;

  WeeklySummary({
    required this.id,
    required this.startDate,
    required this.endDate,
    this.totalPrayers = 0,
    this.completedPrayers = 0,
    this.totalQuranTime = 0,
    this.totalDuaCount = 0,
    this.totalTasbeehCount = 0,
    this.averageMood = 3.0,
    this.streakDays = 0,
    Map<String, int>? activityPattern,
    DateTime? updatedAt,
  })  : activityPattern = activityPattern ?? {},
        updatedAt = updatedAt ?? DateTime.now();

  double get prayerPercentage =>
      totalPrayers > 0 ? (completedPrayers / totalPrayers) * 100 : 0;
  double get averageDailyQuranTime => totalQuranTime / 7;
  double get averageDailyDuaCount => totalDuaCount / 7;
  double get averageDailyTasbeehCount => totalTasbeehCount / 7;
}

@HiveType(typeId: 3)
class MonthlyGoal extends HiveObject {
  @HiveField(0)
  String id; // Format: YYYY-MM

  @HiveField(1)
  int targetPrayers;

  @HiveField(2)
  int targetQuranTime; // in minutes

  @HiveField(3)
  int targetDuaCount;

  @HiveField(4)
  int targetTasbeehCount;

  @HiveField(5)
  List<String> specificGoals;

  @HiveField(6)
  bool isCompleted;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  DateTime? completedAt;

  MonthlyGoal({
    required this.id,
    this.targetPrayers = 140, // 5 prayers * 28 days
    this.targetQuranTime = 600, // 20 minutes daily
    this.targetDuaCount = 140, // 5 daily
    this.targetTasbeehCount = 2800, // 100 daily
    List<String>? specificGoals,
    this.isCompleted = false,
    DateTime? createdAt,
    this.completedAt,
  })  : specificGoals = specificGoals ?? [],
        createdAt = createdAt ?? DateTime.now();
}
