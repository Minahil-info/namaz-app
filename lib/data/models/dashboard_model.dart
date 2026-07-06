import 'package:hive/hive.dart';

@HiveType(typeId: 4)
enum WidgetType {
  @HiveField(0)
  prayerTimes,

  @HiveField(1)
  quickAccess,

  @HiveField(2)
  dailyReminder,

  @HiveField(3)
  tasbeehTracker,

  @HiveField(4)
  progressOverview,

  @HiveField(5)
  weeklySummary,

  @HiveField(6)
  monthlyGoals,

  @HiveField(7)
  analytics,

  @HiveField(8)
  weather,

  @HiveField(9)
  streak,

  @HiveField(10)
  recentActivity,

  @HiveField(11)
  motivationalQuote,
}

@HiveType(typeId: 5)
class DashboardWidget {
  @HiveField(0)
  final WidgetType type;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String icon;

  @HiveField(4)
  final int defaultSize; // 1 = small, 2 = medium, 3 = large

  @HiveField(5)
  final bool isVisible;

  @HiveField(6)
  final int position;

  @HiveField(7)
  final Map<String, dynamic> settings;

  DashboardWidget({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    this.defaultSize = 2,
    this.isVisible = true,
    this.position = 0,
    this.settings = const {},
  });
}

@HiveType(typeId: 6)
class DashboardLayout {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<DashboardWidget> widgets;

  @HiveField(3)
  bool isDefault;

  @HiveField(4)
  DateTime createdAt;

  @HiveField(5)
  DateTime updatedAt;

  DashboardLayout({
    required this.id,
    required this.name,
    required this.widgets,
    this.isDefault = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  static DashboardLayout defaultLayout() {
    return DashboardLayout(
      id: 'default',
      name: 'Default Layout',
      isDefault: true,
      widgets: [
        DashboardWidget(
          type: WidgetType.prayerTimes,
          title: 'Prayer Times',
          description: 'Today\'s prayer schedule',
          icon: '🕌',
          defaultSize: 3,
          position: 0,
        ),
        DashboardWidget(
          type: WidgetType.weather,
          title: 'Weather',
          description: 'Current weather and location',
          icon: '☀️',
          defaultSize: 1,
          position: 1,
        ),
        DashboardWidget(
          type: WidgetType.tasbeehTracker,
          title: 'Tasbeeh Tracker',
          description: 'Track your daily tasbeeh',
          icon: '📿',
          defaultSize: 2,
          position: 2,
        ),
        DashboardWidget(
          type: WidgetType.quickAccess,
          title: 'Quick Access',
          description: 'Quick links to features',
          icon: '⚡',
          defaultSize: 2,
          position: 3,
        ),
        DashboardWidget(
          type: WidgetType.dailyReminder,
          title: 'Daily Reminder',
          description: 'Islamic quote or hadith',
          icon: '💭',
          defaultSize: 2,
          position: 4,
        ),
        DashboardWidget(
          type: WidgetType.progressOverview,
          title: 'Progress Overview',
          description: 'Today\'s progress summary',
          icon: '📊',
          defaultSize: 2,
          position: 5,
        ),
        DashboardWidget(
          type: WidgetType.streak,
          title: 'Streak',
          description: 'Your current streak',
          icon: '🔥',
          defaultSize: 1,
          position: 6,
        ),
        DashboardWidget(
          type: WidgetType.weeklySummary,
          title: 'Weekly Summary',
          description: 'This week\'s progress',
          icon: '📅',
          defaultSize: 2,
          position: 7,
          isVisible: false,
        ),
        DashboardWidget(
          type: WidgetType.monthlyGoals,
          title: 'Monthly Goals',
          description: 'Track your monthly goals',
          icon: '🎯',
          defaultSize: 2,
          position: 8,
          isVisible: false,
        ),
        DashboardWidget(
          type: WidgetType.analytics,
          title: 'Analytics',
          description: 'Detailed insights',
          icon: '📈',
          defaultSize: 2,
          position: 9,
          isVisible: false,
        ),
      ],
    );
  }
}

@HiveType(typeId: 7)
class UserPreferences {
  @HiveField(0)
  String userId;

  @HiveField(1)
  String currentLayoutId;

  @HiveField(2)
  List<String> favoriteWidgets;

  @HiveField(3)
  Map<String, dynamic> widgetSettings;

  @HiveField(4)
  bool showAnimations;

  @HiveField(5)
  bool showWelcomeMessage;

  @HiveField(6)
  int dashboardRefreshRate; // in minutes

  @HiveField(7)
  DateTime updatedAt;

  UserPreferences({
    required this.userId,
    this.currentLayoutId = 'default',
    List<String>? favoriteWidgets,
    Map<String, dynamic>? widgetSettings,
    this.showAnimations = true,
    this.showWelcomeMessage = true,
    this.dashboardRefreshRate = 5,
    DateTime? updatedAt,
  })  : favoriteWidgets = favoriteWidgets ?? [],
        widgetSettings = widgetSettings ?? {},
        updatedAt = updatedAt ?? DateTime.now();

  factory UserPreferences.defaultForUser(String userId) {
    return UserPreferences(userId: userId);
  }
}
