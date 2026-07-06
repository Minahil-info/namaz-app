import 'package:hive/hive.dart';
import 'package:deen_connect/data/models/dashboard_model.dart';
import 'dart:convert';

class DashboardService {
  static final DashboardService _instance = DashboardService._internal();
  factory DashboardService() => _instance;
  DashboardService._internal();

  late Box<DashboardLayout> _layoutBox;
  late Box<UserPreferences> _preferencesBox;
  late DashboardLayout _defaultLayout;

  Future<void> init() async {
    _layoutBox = await Hive.openBox<DashboardLayout>('dashboardLayouts');
    _preferencesBox = await Hive.openBox<UserPreferences>('userPreferences');

    // Create default layout if not exists
    if (!_layoutBox.containsKey('default')) {
      _defaultLayout = DashboardLayout.defaultLayout();
      await _layoutBox.put('default', _defaultLayout);
    } else {
      _defaultLayout = _layoutBox.get('default')!;
    }
  }

  // Layout Management
  Future<List<DashboardLayout>> getAllLayouts() async {
    return _layoutBox.values.toList();
  }

  Future<DashboardLayout> getLayout(String layoutId) async {
    return _layoutBox.get(layoutId) ?? _defaultLayout;
  }

  Future<DashboardLayout> getCurrentLayout(String userId) async {
    final prefs = await getUserPreferences(userId);
    return await getLayout(prefs.currentLayoutId);
  }

  Future<void> saveLayout(DashboardLayout layout) async {
    await _layoutBox.put(layout.id, layout);
  }

  Future<void> createNewLayout(String name, String userId) async {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final newLayout = DashboardLayout(
      id: 'custom_${userId}_$timestamp',
      name: name,
      widgets: _defaultLayout.widgets
          .map((w) => DashboardWidget(
                type: w.type,
                title: w.title,
                description: w.description,
                icon: w.icon,
                defaultSize: w.defaultSize,
                isVisible: w.isVisible,
                position: w.position,
                settings: w.settings,
              ))
          .toList(),
    );

    await saveLayout(newLayout);
    await setCurrentLayout(userId, newLayout.id);
  }

  Future<void> deleteLayout(String layoutId) async {
    if (layoutId != 'default') {
      await _layoutBox.delete(layoutId);
    }
  }

  // Widget Management
  Future<void> updateWidgetVisibility(
    String layoutId,
    WidgetType widgetType,
    bool isVisible,
  ) async {
    final layout = await getLayout(layoutId);
    final updatedWidgets = layout.widgets.map((widget) {
      if (widget.type == widgetType) {
        return DashboardWidget(
          type: widget.type,
          title: widget.title,
          description: widget.description,
          icon: widget.icon,
          defaultSize: widget.defaultSize,
          isVisible: isVisible,
          position: widget.position,
          settings: widget.settings,
        );
      }
      return widget;
    }).toList();

    layout.widgets = updatedWidgets;
    layout.updatedAt = DateTime.now();
    await saveLayout(layout);
  }

  Future<void> updateWidgetPosition(
    String layoutId,
    WidgetType widgetType,
    int newPosition,
  ) async {
    final layout = await getLayout(layoutId);
    final widgets = List<DashboardWidget>.from(layout.widgets);

    // Find the widget to move
    final widgetIndex = widgets.indexWhere((w) => w.type == widgetType);
    if (widgetIndex == -1) return;

    final widgetToMove = widgets.removeAt(widgetIndex);

    // Update positions of other widgets
    for (int i = 0; i < widgets.length; i++) {
      if (widgets[i].position >= newPosition) {
        widgets[i] = DashboardWidget(
          type: widgets[i].type,
          title: widgets[i].title,
          description: widgets[i].description,
          icon: widgets[i].icon,
          defaultSize: widgets[i].defaultSize,
          isVisible: widgets[i].isVisible,
          position: widgets[i].position + 1,
          settings: widgets[i].settings,
        );
      }
    }

    // Insert the moved widget

// remove old widget
    final oldWidget = widgets.removeAt(widgetIndex);

// create NEW widget with updated position
    final movedWidget = DashboardWidget(
      type: oldWidget.type,
      title: oldWidget.title,
      description: oldWidget.description,
      icon: oldWidget.icon,
      defaultSize: oldWidget.defaultSize,
      isVisible: oldWidget.isVisible,
      position: newPosition,
      settings: oldWidget.settings,
    );

// insert safely
    widgets.insert(
      newPosition.clamp(0, widgets.length).toInt(),
      movedWidget,
    );
    widgets.insert(newPosition.clamp(0, widgets.length), widgetToMove);

    // Reorder all widgets
    widgets.sort((a, b) => a.position.compareTo(b.position));
    for (int i = 0; i < widgets.length; i++) {
      widgets[i] = DashboardWidget(
        type: widgets[i].type,
        title: widgets[i].title,
        description: widgets[i].description,
        icon: widgets[i].icon,
        defaultSize: widgets[i].defaultSize,
        isVisible: widgets[i].isVisible,
        position: i,
        settings: widgets[i].settings,
      );
    }

    layout.widgets = widgets;
    layout.updatedAt = DateTime.now();
    await saveLayout(layout);
  }

  Future<void> updateWidgetSettings(
    String layoutId,
    WidgetType widgetType,
    Map<String, dynamic> newSettings,
  ) async {
    final layout = await getLayout(layoutId);
    final updatedWidgets = layout.widgets.map((widget) {
      if (widget.type == widgetType) {
        return DashboardWidget(
          type: widget.type,
          title: widget.title,
          description: widget.description,
          icon: widget.icon,
          defaultSize: widget.defaultSize,
          isVisible: widget.isVisible,
          position: widget.position,
          settings: {...widget.settings, ...newSettings},
        );
      }
      return widget;
    }).toList();

    layout.widgets = updatedWidgets;
    layout.updatedAt = DateTime.now();
    await saveLayout(layout);
  }

  Future<List<DashboardWidget>> getVisibleWidgets(String userId) async {
    final layout = await getCurrentLayout(userId);
    return layout.widgets.where((widget) => widget.isVisible).toList()
      ..sort((a, b) => a.position.compareTo(b.position));
  }

  // User Preferences
  Future<UserPreferences> getUserPreferences(String userId) async {
    if (_preferencesBox.containsKey(userId)) {
      return _preferencesBox.get(userId)!;
    } else {
      final defaultPrefs = UserPreferences.defaultForUser(userId);
      await _preferencesBox.put(userId, defaultPrefs);
      return defaultPrefs;
    }
  }

  Future<void> updateUserPreferences(
    String userId,
    UserPreferences prefs,
  ) async {
    prefs.updatedAt = DateTime.now();
    await _preferencesBox.put(userId, prefs);
  }

  Future<void> setCurrentLayout(String userId, String layoutId) async {
    final prefs = await getUserPreferences(userId);
    prefs.currentLayoutId = layoutId;
    prefs.updatedAt = DateTime.now();
    await updateUserPreferences(userId, prefs);
  }

  Future<void> toggleWidgetFavorite(
      String userId, WidgetType widgetType) async {
    final prefs = await getUserPreferences(userId);
    final widgetTypeStr = widgetType.toString().split('.').last;

    if (prefs.favoriteWidgets.contains(widgetTypeStr)) {
      prefs.favoriteWidgets.remove(widgetTypeStr);
    } else {
      prefs.favoriteWidgets.add(widgetTypeStr);
    }

    await updateUserPreferences(userId, prefs);
  }

  Future<void> updateWidgetSetting(
    String userId,
    WidgetType widgetType,
    String key,
    dynamic value,
  ) async {
    final prefs = await getUserPreferences(userId);
    final widgetTypeStr = widgetType.toString().split('.').last;

    if (!prefs.widgetSettings.containsKey(widgetTypeStr)) {
      prefs.widgetSettings[widgetTypeStr] = {};
    }

    prefs.widgetSettings[widgetTypeStr][key] = value;
    await updateUserPreferences(userId, prefs);
  }

  // Dashboard Themes
  Future<void> saveDashboardTheme(
    String userId,
    String themeName,
    Map<String, dynamic> themeSettings,
  ) async {
    final prefs = await getUserPreferences(userId);
    prefs.widgetSettings['theme_$themeName'] = themeSettings;
    await updateUserPreferences(userId, prefs);
  }

  Future<Map<String, dynamic>> getDashboardTheme(
    String userId,
    String themeName,
  ) async {
    final prefs = await getUserPreferences(userId);
    return prefs.widgetSettings['theme_$themeName'] ?? {};
  }

  // Export/Import Layout
  Future<String> exportLayout(String layoutId) async {
    final layout = await getLayout(layoutId);
    return layout.toJson().toString();
  }

  Future<DashboardLayout> importLayout(
    String jsonString,
    String userId,
    String layoutName,
  ) async {
    try {
      final data = Map<String, dynamic>.from(json.decode(jsonString));
      final timestamp = DateTime.now().millisecondsSinceEpoch;

      final importedLayout = DashboardLayout(
        id: 'imported_${userId}_$timestamp',
        name: layoutName,
        widgets: (data['widgets'] as List)
            .map((w) => DashboardWidget(
                  type: WidgetType.values
                      .firstWhere((e) => e.toString() == w['type']),
                  title: w['title'],
                  description: w['description'],
                  icon: w['icon'],
                  defaultSize: w['defaultSize'],
                  isVisible: w['isVisible'],
                  position: w['position'],
                  settings: Map<String, dynamic>.from(w['settings']),
                ))
            .toList(),
      );

      await saveLayout(importedLayout);
      return importedLayout;
    } catch (e) {
      throw Exception('Failed to import layout: $e');
    }
  }

  // Analytics for Dashboard Usage
  Future<Map<String, dynamic>> getDashboardAnalytics(String userId) async {
    final prefs = await getUserPreferences(userId);
    final layout = await getCurrentLayout(userId);

    final visibleWidgets = layout.widgets.where((w) => w.isVisible).length;
    final totalWidgets = layout.widgets.length;
    final favoriteWidgets = prefs.favoriteWidgets.length;

    return {
      'totalWidgets': totalWidgets,
      'visibleWidgets': visibleWidgets,
      'favoriteWidgets': favoriteWidgets,
      'widgetVisibilityPercentage': (visibleWidgets / totalWidgets) * 100,
      'lastUpdated': prefs.updatedAt,
      'refreshRate': prefs.dashboardRefreshRate,
      'showAnimations': prefs.showAnimations,
    };
  }

  Future<void> resetToDefault(String userId) async {
    // Reset user preferences
    final defaultPrefs = UserPreferences.defaultForUser(userId);
    await updateUserPreferences(userId, defaultPrefs);

    // Reset to default layout
    await setCurrentLayout(userId, 'default');
  }
}

// Extension for JSON serialization
extension DashboardLayoutJson on DashboardLayout {
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'widgets': widgets.map((w) => w.toJson()).toList(),
        'isDefault': isDefault,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}

extension DashboardWidgetJson on DashboardWidget {
  Map<String, dynamic> toJson() => {
        'type': type.toString(),
        'title': title,
        'description': description,
        'icon': icon,
        'defaultSize': defaultSize,
        'isVisible': isVisible,
        'position': position,
        'settings': settings,
      };
}
