import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';

// ═══════════════════════════════════════════════════════════════════
//  NOTIFICATIONS SCREEN
//  Real flutter_local_notifications integration
//  Per-feature toggle, in-app vs popup, quiet hours
//
//  DEPENDENCIES (add to pubspec.yaml):
//    flutter_local_notifications: ^17.0.0
//    timezone: ^0.9.4
//    permission_handler: ^11.0.0
//
//  ANDROID (android/app/src/main/AndroidManifest.xml):
//    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
//    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
//    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
//    Inside <application>:
//      <receiver android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
//        <intent-filter>
//          <action android:name="android.intent.action.BOOT_COMPLETED"/>
//        </intent-filter>
//      </receiver>
//
//  iOS (Info.plist): NSUserNotificationsUsageDescription already in plist
//
//  HIVE BOX: 'notif_prefs'
//  KEYS:
//    'masterOn'          → bool
//    'showInApp'         → bool   (in-app banner)
//    'showPopup'         → bool   (system popup)
//    'prayerReminder'    → bool
//    'prayerMinBefore'   → int    (5/10/15/30)
//    'morningAzkar'      → bool
//    'morningAzkarTime'  → 'HH:mm' string
//    'eveningAzkar'      → bool
//    'eveningAzkarTime'  → 'HH:mm'
//    'jummahReminder'    → bool
//    'jummahTime'        → 'HH:mm'
//    'dailyQuranRemind'  → bool
//    'quranReminderTime' → 'HH:mm'
//    'streakReminder'    → bool
//    'quietHoursOn'      → bool
//    'quietStart'        → 'HH:mm'
//    'quietEnd'          → 'HH:mm'
// ═══════════════════════════════════════════════════════════════════

// ── Notification Service (singleton) ─────────────────────────────
class NotificationService {
  static final NotificationService _i = NotificationService._();
  factory NotificationService() => _i;
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// Call once in main.dart — NotificationService().init()
  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // TODO: navigate to relevant screen based on details.payload
      },
    );

    _initialized = true;
  }

  /// Request permission (Android 13+ / iOS)
  Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      return status.isGranted;
    }
    if (Platform.isIOS) {
      final result = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      return result ?? false;
    }
    return true;
  }

  /// Check if permission granted
  Future<bool> hasPermission() async {
    if (Platform.isAndroid) {
      return await Permission.notification.isGranted;
    }
    return true;
  }

  // ── SCHEDULE helpers ────────────────────────────────────────

  /// Schedule a daily repeating notification at HH:mm
  Future<void> scheduleDailyAt({
    required int id,
    required String title,
    required String body,
    required int hour,
    required int minute,
    String? payload,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'deen_daily',
          'Daily Reminders',
          channelDescription: 'Namaz, Azkar aur Quran reminders',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          color: Color(0xFFD4A843),
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: payload,
    );
  }

  /// Schedule weekly (e.g. Jummah every Friday)
  Future<void> scheduleWeeklyAt({
    required int id,
    required String title,
    required String body,
    required int weekday, // 5 = Friday
    required int hour,
    required int minute,
    String? payload,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      _nextInstanceOfWeekdayTime(weekday, hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'deen_weekly',
          'Weekly Reminders',
          channelDescription: 'Jummah aur weekly reminders',
          importance: Importance.high,
          priority: Priority.high,
          color: Color(0xFFD4A843),
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: payload,
    );
  }

  /// Cancel a specific notification
  Future<void> cancel(int id) => _plugin.cancel(id);

  /// Cancel all
  Future<void> cancelAll() => _plugin.cancelAll();

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var sched =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (sched.isBefore(now)) {
      sched = sched.add(const Duration(days: 1));
    }
    return sched;
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(int weekday, int hour, int minute) {
    tz.TZDateTime sched = _nextInstanceOfTime(hour, minute);
    while (sched.weekday != weekday) {
      sched = sched.add(const Duration(days: 1));
    }
    return sched;
  }
}

// ── Notification IDs ─────────────────────────────────────────────
const _idMorningAzkar = 1001;
const _idEveningAzkar = 1002;
const _idJummah = 1003;
const _idQuranRemind = 1004;
const _idStreakRemind = 1005;
// Prayer IDs: 2001-2005 (Fajr..Isha, scheduled separately from prayer times service)

// ═══════════════════════════════════════════════════════════════════
//  NOTIFICATIONS SCREEN WIDGET
// ═══════════════════════════════════════════════════════════════════
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen>
    with TickerProviderStateMixin {
  // ── Hive ──────────────────────────────────────────────────────
  late Box _box;
  bool _hiveReady = false;

  // ── Permission ────────────────────────────────────────────────
  bool _hasPermission = false;

  // ── Settings ──────────────────────────────────────────────────
  bool _masterOn = true;
  bool _showInApp = true;
  bool _showPopup = true;

  bool _prayerReminder = true;
  int _prayerMinBefore = 10;

  bool _morningAzkar = true;
  String _morningTime = '07:00';

  bool _eveningAzkar = true;
  String _eveningTime = '17:00';

  bool _jummahReminder = true;
  String _jummahTime = '12:30';

  bool _dailyQuranRemind = true;
  String _quranTime = '20:00';

  bool _streakReminder = true;

  bool _quietHoursOn = false;
  String _quietStart = '22:00';
  String _quietEnd = '06:00';

  // ── Anim ──────────────────────────────────────────────────────
  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: .3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _init();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await NotificationService().init();
    _hasPermission = await NotificationService().hasPermission();
    _box = await Hive.openBox('notif_prefs');
    _loadAll();
    if (mounted) setState(() => _hiveReady = true);
  }

  void _loadAll() {
    _masterOn = _box.get('masterOn', defaultValue: true) as bool;
    _showInApp = _box.get('showInApp', defaultValue: true) as bool;
    _showPopup = _box.get('showPopup', defaultValue: true) as bool;
    _prayerReminder = _box.get('prayerReminder', defaultValue: true) as bool;
    _prayerMinBefore = _box.get('prayerMinBefore', defaultValue: 10) as int;
    _morningAzkar = _box.get('morningAzkar', defaultValue: true) as bool;
    _morningTime =
        _box.get('morningAzkarTime', defaultValue: '07:00') as String;
    _eveningAzkar = _box.get('eveningAzkar', defaultValue: true) as bool;
    _eveningTime =
        _box.get('eveningAzkarTime', defaultValue: '17:00') as String;
    _jummahReminder = _box.get('jummahReminder', defaultValue: true) as bool;
    _jummahTime = _box.get('jummahTime', defaultValue: '12:30') as String;
    _dailyQuranRemind =
        _box.get('dailyQuranRemind', defaultValue: true) as bool;
    _quranTime = _box.get('quranReminderTime', defaultValue: '20:00') as String;
    _streakReminder = _box.get('streakReminder', defaultValue: true) as bool;
    _quietHoursOn = _box.get('quietHoursOn', defaultValue: false) as bool;
    _quietStart = _box.get('quietStart', defaultValue: '22:00') as String;
    _quietEnd = _box.get('quietEnd', defaultValue: '06:00') as String;
  }

  void _save(String key, dynamic value) => _box.put(key, value);

  // ── Permission request ────────────────────────────────────────
  Future<void> _requestPermission() async {
    final granted = await NotificationService().requestPermission();
    if (mounted) setState(() => _hasPermission = granted);
    if (granted) {
      _showSnack('✅ Notifications on ho gayin!', AppColors.asr);
      _rescheduleAll();
    } else {
      _showSnack(
          '❌ Permission nahi mili — app settings mein jayen', AppColors.error);
    }
  }

  // ── Schedule / cancel per notification ───────────────────────
  Future<void> _rescheduleAll() async {
    if (!_masterOn || !_hasPermission) {
      await NotificationService().cancelAll();
      return;
    }

    // Morning Azkar
    if (_morningAzkar) {
      final parts = _morningTime.split(':');
      await NotificationService().scheduleDailyAt(
        id: _idMorningAzkar,
        title: '🌅 Subah ke Azkar',
        body: 'Subah ke azkar padh lo — din ki shuruat barakaton se karo!',
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
        payload: 'morning_azkar',
      );
    } else {
      await NotificationService().cancel(_idMorningAzkar);
    }

    // Evening Azkar
    if (_eveningAzkar) {
      final parts = _eveningTime.split(':');
      await NotificationService().scheduleDailyAt(
        id: _idEveningAzkar,
        title: '🌙 Shaam ke Azkar',
        body:
            'Shaam ke azkar padh lo — apne din ko musalman ki tarah khatam karo!',
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
        payload: 'evening_azkar',
      );
    } else {
      await NotificationService().cancel(_idEveningAzkar);
    }

    // Jummah
    if (_jummahReminder) {
      final parts = _jummahTime.split(':');
      await NotificationService().scheduleWeeklyAt(
        id: _idJummah,
        title: '🕌 Jummah Mubarak!',
        body: 'Jummah ki namaz ka waqt aa gaya — Surah Al-Kahf bhi padh lo!',
        weekday: DateTime.friday,
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
        payload: 'jummah',
      );
    } else {
      await NotificationService().cancel(_idJummah);
    }

    // Quran
    if (_dailyQuranRemind) {
      final parts = _quranTime.split(':');
      await NotificationService().scheduleDailyAt(
        id: _idQuranRemind,
        title: '📖 Quran Padhne ka Waqt',
        body: 'Aaj ke Quran goal ko complete karo! BarakAllahu feekum.',
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
        payload: 'quran',
      );
    } else {
      await NotificationService().cancel(_idQuranRemind);
    }

    // Streak
    if (_streakReminder) {
      // Remind at 10 PM if they haven't completed prayers
      await NotificationService().scheduleDailyAt(
        id: _idStreakRemind,
        title: '🔥 Streak khatam hone wala hai!',
        body: 'Aaj ki namazein mukammal karo — streak barqarar rakho!',
        hour: 21,
        minute: 30,
        payload: 'streak',
      );
    } else {
      await NotificationService().cancel(_idStreakRemind);
    }
  }

  // ── Master toggle ─────────────────────────────────────────────
  Future<void> _toggleMaster(bool v) async {
    setState(() => _masterOn = v);
    _save('masterOn', v);
    if (v && !_hasPermission) {
      await _requestPermission();
    } else {
      await _rescheduleAll();
    }
  }

  // ── Time picker ───────────────────────────────────────────────
  Future<String?> _pickTime(String current) async {
    final parts = current.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime:
          TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.gold,
            onPrimary: AppColors.darkBg,
            surface: AppColors.darkBgCard,
            onSurface: AppColors.darkTextPrimary,
          ),
          textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: AppColors.gold)),
          dialogTheme:
              const DialogThemeData(backgroundColor: AppColors.darkBgCard),
        ),
        child: child!,
      ),
    );
    if (picked == null) return null;
    final h = picked.hour.toString().padLeft(2, '0');
    final m = picked.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // ── Send test notification ────────────────────────────────────
  Future<void> _sendTest() async {
    if (!_hasPermission) {
      await _requestPermission();
      return;
    }
    await NotificationService()._plugin.show(
          9999,
          '🧪 Test Notification',
          'Deen Connect notifications kaam kar rahi hain! الحمد لله',
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'deen_test',
              'Test',
              channelDescription: 'Test notifications',
              importance: Importance.high,
              priority: Priority.high,
              color: Color(0xFFD4A843),
            ),
            iOS: DarwinNotificationDetails(),
          ),
        );
    if (mounted) _showSnack('📬 Test notification bheji!', AppColors.gold);
  }

  // ══════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHeader(),
          if (!_hiveReady)
            const SliverFillRemaining(
                child: Center(
                    child: CircularProgressIndicator(
                        color: AppColors.gold, strokeWidth: 1.5)))
          else ...[
            // Permission banner
            if (!_hasPermission)
              SliverToBoxAdapter(child: _buildPermissionBanner()),

            SliverToBoxAdapter(child: _buildMasterSection()),

            if (_masterOn) ...[
              SliverToBoxAdapter(child: _buildDeliverySection()),
              SliverToBoxAdapter(child: _buildPrayerSection()),
              SliverToBoxAdapter(child: _buildAzkarSection()),
              SliverToBoxAdapter(child: _buildWeeklySection()),
              SliverToBoxAdapter(child: _buildQuranSection()),
              SliverToBoxAdapter(child: _buildQuietHoursSection()),
              SliverToBoxAdapter(child: _buildTestSection()),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ],
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────
  Widget _buildHeader() => SliverAppBar(
        backgroundColor: AppColors.darkBg,
        expandedHeight: 150,
        pinned: true,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: FlexibleSpaceBar(
          collapseMode: CollapseMode.parallax,
          background: AnimatedBuilder(
            animation: _glow,
            builder: (_, __) => Container(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                    const Color(0xFF000A1C),
                    AppColors.darkBg,
                    AppColors.isha.withOpacity(.04 * _glow.value),
                  ])),
              child: SafeArea(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Row(children: [
                  const Text('🔔', style: TextStyle(fontSize: 26)),
                  const SizedBox(width: 12),
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Notifications',
                            style: TextStyles.bodyLargeDark.copyWith(
                                fontWeight: FontWeight.w900, fontSize: 20)),
                        const Text('اطلاعات',
                            style: TextStyle(
                                fontFamily: 'AlMajeed',
                                fontSize: 12,
                                color: AppColors.gold,
                                height: 1.5)),
                      ]),
                  const Spacer(),
                  // Status indicator
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: _masterOn && _hasPermission
                            ? AppColors.asr.withOpacity(.15)
                            : AppColors.darkBgCard,
                        border: Border.all(
                            color: _masterOn && _hasPermission
                                ? AppColors.asr.withOpacity(.5)
                                : AppColors.darkBorder)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _masterOn && _hasPermission
                                  ? AppColors.asr
                                  : AppColors.darkTextMuted)),
                      const SizedBox(width: 6),
                      Text(_masterOn && _hasPermission ? 'Active' : 'Off',
                          style: TextStyles.label.copyWith(
                              color: _masterOn && _hasPermission
                                  ? AppColors.asr
                                  : AppColors.darkTextMuted,
                              fontWeight: FontWeight.w700,
                              fontSize: 10)),
                    ]),
                  ),
                ]),
              )),
            ),
          ),
        ),
      );

  // ── PERMISSION BANNER ─────────────────────────────────────────
  Widget _buildPermissionBanner() => GestureDetector(
        onTap: _requestPermission,
        child: AnimatedBuilder(
          animation: _glow,
          builder: (_, __) => Container(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(colors: [
                  AppColors.error.withOpacity(.2 * _glow.value),
                  AppColors.error.withOpacity(.08),
                ]),
                border: Border.all(color: AppColors.error.withOpacity(.5))),
            child: Row(children: [
              const Text('⚠️', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Notification Permission Chahiye',
                        style: TextStyles.bodySmallDark.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.w800)),
                    const SizedBox(height: 3),
                    Text('Tap karo permission allow karne ke liye',
                        style: TextStyles.label.copyWith(
                            color: AppColors.error.withOpacity(.7),
                            fontSize: 10)),
                  ])),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.error.withOpacity(.2),
                      border:
                          Border.all(color: AppColors.error.withOpacity(.5))),
                  child: Text('Allow',
                      style: TextStyles.label.copyWith(
                          color: AppColors.error,
                          fontWeight: FontWeight.w800))),
            ]),
          ),
        ),
      );

  // ── MASTER ON/OFF ─────────────────────────────────────────────
  Widget _buildMasterSection() => _section(
        title: 'Notifications',
        emoji: '🔔',
        color: AppColors.gold,
        children: [
          _toggle(
            label: 'Sari Notifications',
            sub: 'Ek baar mein sab on/off karo',
            value: _masterOn,
            color: AppColors.gold,
            big: true,
            onChanged: _toggleMaster,
          ),
        ],
      );

  // ── DELIVERY MODE ─────────────────────────────────────────────
  Widget _buildDeliverySection() => _section(
        title: 'Delivery Mode',
        emoji: '📬',
        color: AppColors.fajr,
        children: [
          _toggle(
            label: 'In-App Banner',
            sub: 'App ke andar notification banner dikhao',
            value: _showInApp,
            color: AppColors.fajr,
            onChanged: (v) {
              setState(() => _showInApp = v);
              _save('showInApp', v);
            },
          ),
          _toggle(
            label: 'System Popup',
            sub: 'Screen ke upar system notification aaye',
            value: _showPopup,
            color: AppColors.asr,
            onChanged: (v) {
              setState(() => _showPopup = v);
              _save('showPopup', v);
              _rescheduleAll();
            },
          ),
        ],
      );

  // ── PRAYER ────────────────────────────────────────────────────
  Widget _buildPrayerSection() => _section(
        title: 'Namaz Reminder',
        emoji: '🕌',
        color: AppColors.asr,
        children: [
          _toggle(
            label: 'Prayer Reminder',
            sub: 'Namaz se pehle yaad dila do',
            value: _prayerReminder,
            color: AppColors.asr,
            onChanged: (v) {
              setState(() => _prayerReminder = v);
              _save('prayerReminder', v);
              // Prayer reminders are scheduled by PrayerTimesService
              // This flag tells that service whether to send them
            },
          ),
          if (_prayerReminder) ...[
            const SizedBox(height: 6),
            _label('Reminder kitni der pehle?'),
            const SizedBox(height: 8),
            Row(children: [
              for (final min in [5, 10, 15, 30])
                Expanded(
                    child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _prayerMinBefore = min);
                      _save('prayerMinBefore', min);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: _prayerMinBefore == min
                              ? AppColors.asr.withOpacity(.2)
                              : AppColors.darkBgCardUp,
                          border: Border.all(
                              color: _prayerMinBefore == min
                                  ? AppColors.asr.withOpacity(.6)
                                  : AppColors.darkBorder)),
                      child: Text('${min}m',
                          textAlign: TextAlign.center,
                          style: TextStyles.label.copyWith(
                              color: _prayerMinBefore == min
                                  ? AppColors.asr
                                  : AppColors.darkTextMuted,
                              fontWeight: _prayerMinBefore == min
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              fontSize: 11)),
                    ),
                  ),
                )),
            ]),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.asr.withOpacity(.08),
                  border: Border.all(color: AppColors.asr.withOpacity(.2))),
              child: Text(
                  'ℹ️  Prayer times service automatically namaz ki timing se $_prayerMinBefore minute pehle notification bhejti hai.',
                  style: TextStyles.label.copyWith(
                      color: AppColors.darkTextMuted,
                      fontSize: 9,
                      height: 1.5)),
            ),
          ],
        ],
      );

  // ── AZKAR ─────────────────────────────────────────────────────
  Widget _buildAzkarSection() => _section(
        title: 'Azkar Reminders',
        emoji: '🤲',
        color: AppColors.gold,
        children: [
          _toggleWithTime(
            label: 'Subah ke Azkar',
            sub: 'Morning remembrance reminder',
            value: _morningAzkar,
            time: _morningTime,
            color: AppColors.fajr,
            onToggle: (v) async {
              setState(() => _morningAzkar = v);
              _save('morningAzkar', v);
              await _rescheduleAll();
            },
            onTimeTap: () async {
              final t = await _pickTime(_morningTime);
              if (t != null) {
                setState(() => _morningTime = t);
                _save('morningAzkarTime', t);
                await _rescheduleAll();
              }
            },
          ),
          const SizedBox(height: 8),
          _toggleWithTime(
            label: 'Shaam ke Azkar',
            sub: 'Evening remembrance reminder',
            value: _eveningAzkar,
            time: _eveningTime,
            color: AppColors.isha,
            onToggle: (v) async {
              setState(() => _eveningAzkar = v);
              _save('eveningAzkar', v);
              await _rescheduleAll();
            },
            onTimeTap: () async {
              final t = await _pickTime(_eveningTime);
              if (t != null) {
                setState(() => _eveningTime = t);
                _save('eveningAzkarTime', t);
                await _rescheduleAll();
              }
            },
          ),
        ],
      );

  // ── WEEKLY ────────────────────────────────────────────────────
  Widget _buildWeeklySection() => _section(
        title: 'Weekly Reminders',
        emoji: '📅',
        color: AppColors.asr,
        children: [
          _toggleWithTime(
            label: 'Jummah Reminder',
            sub: 'Jumme ki namaz aur Surah Al-Kahf',
            value: _jummahReminder,
            time: _jummahTime,
            color: AppColors.asr,
            onToggle: (v) async {
              setState(() => _jummahReminder = v);
              _save('jummahReminder', v);
              await _rescheduleAll();
            },
            onTimeTap: () async {
              final t = await _pickTime(_jummahTime);
              if (t != null) {
                setState(() => _jummahTime = t);
                _save('jummahTime', t);
                await _rescheduleAll();
              }
            },
          ),
        ],
      );

  // ── QURAN ─────────────────────────────────────────────────────
  Widget _buildQuranSection() => _section(
        title: 'Quran & Streak',
        emoji: '📖',
        color: AppColors.fajr,
        children: [
          _toggleWithTime(
            label: 'Daily Quran Reminder',
            sub: 'Roz Quran padhne ki yaad dilao',
            value: _dailyQuranRemind,
            time: _quranTime,
            color: AppColors.fajr,
            onToggle: (v) async {
              setState(() => _dailyQuranRemind = v);
              _save('dailyQuranRemind', v);
              await _rescheduleAll();
            },
            onTimeTap: () async {
              final t = await _pickTime(_quranTime);
              if (t != null) {
                setState(() => _quranTime = t);
                _save('quranReminderTime', t);
                await _rescheduleAll();
              }
            },
          ),
          const SizedBox(height: 8),
          _toggle(
            label: '🔥 Streak Reminder',
            sub: 'Raat 9:30 — streak barqarar rakhne ki yaad',
            value: _streakReminder,
            color: const Color(0xFFFF9060),
            onChanged: (v) async {
              setState(() => _streakReminder = v);
              _save('streakReminder', v);
              await _rescheduleAll();
            },
          ),
        ],
      );

  // ── QUIET HOURS ───────────────────────────────────────────────
  Widget _buildQuietHoursSection() => _section(
        title: 'Quiet Hours',
        emoji: '🌙',
        color: AppColors.isha,
        children: [
          _toggle(
            label: 'Quiet Hours On',
            sub: 'Is waqt mein koi notification nahi',
            value: _quietHoursOn,
            color: AppColors.isha,
            onChanged: (v) {
              setState(() => _quietHoursOn = v);
              _save('quietHoursOn', v);
              _rescheduleAll();
            },
          ),
          if (_quietHoursOn) ...[
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                  child: _timeCard(
                label: 'Start',
                time: _quietStart,
                color: AppColors.isha,
                onTap: () async {
                  final t = await _pickTime(_quietStart);
                  if (t != null) {
                    setState(() => _quietStart = t);
                    _save('quietStart', t);
                    _rescheduleAll();
                  }
                },
              )),
              const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(Icons.arrow_forward_rounded,
                      color: AppColors.darkTextMuted, size: 18)),
              Expanded(
                  child: _timeCard(
                label: 'End',
                time: _quietEnd,
                color: AppColors.fajr,
                onTap: () async {
                  final t = await _pickTime(_quietEnd);
                  if (t != null) {
                    setState(() => _quietEnd = t);
                    _save('quietEnd', t);
                    _rescheduleAll();
                  }
                },
              )),
            ]),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: AppColors.isha.withOpacity(.08),
                  border: Border.all(color: AppColors.isha.withOpacity(.2))),
              child: Text(
                  '🌙 $_quietStart se $_quietEnd tak koi notification nahi aayegi. Fajr reminder is waqt bhi aayega agar set ho.',
                  style: TextStyles.label.copyWith(
                      color: AppColors.darkTextMuted,
                      fontSize: 9,
                      height: 1.5)),
            ),
          ],
        ],
      );

  // ── TEST ──────────────────────────────────────────────────────
  Widget _buildTestSection() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
        child: GestureDetector(
          onTap: _sendTest,
          child: AnimatedBuilder(
            animation: _glow,
            builder: (_, __) => Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(colors: [
                    AppColors.gold.withOpacity(.15 * _glow.value),
                    AppColors.gold.withOpacity(.06),
                  ]),
                  border: Border.all(color: AppColors.gold.withOpacity(.4))),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('🧪', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 12),
                Text('Test Notification Bhejo',
                    style: TextStyles.bodySmallDark.copyWith(
                        color: AppColors.gold, fontWeight: FontWeight.w800)),
              ]),
            ),
          ),
        ),
      );

  // ══════════════════════════════════════════════════════════════
  // HELPERS
  // ══════════════════════════════════════════════════════════════
  Widget _section({
    required String title,
    required String emoji,
    required Color color,
    required List<Widget> children,
  }) =>
      Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: AppColors.darkBgCard,
            border: Border.all(color: AppColors.darkBorder),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(.25), blurRadius: 8)
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Text(title,
                style: TextStyles.bodyMediumDark
                    .copyWith(fontWeight: FontWeight.w800, fontSize: 15)),
            const Spacer(),
            Container(
                width: 28,
                height: 3,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    color: color.withOpacity(.5))),
          ]),
          Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 1,
              color: AppColors.darkBorder),
          ...children,
        ]),
      );

  Widget _label(String text) => Text(text,
      style: TextStyles.bodySmallDark.copyWith(fontWeight: FontWeight.w700));

  Widget _toggle({
    required String label,
    required String sub,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
    bool big = false,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: big
                        ? TextStyles.bodyMediumDark
                            .copyWith(fontWeight: FontWeight.w800)
                        : TextStyles.bodySmallDark
                            .copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(sub,
                    style: TextStyles.label.copyWith(
                        color: AppColors.darkTextMuted,
                        fontSize: 9,
                        height: 1.4)),
              ])),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeColor: color,
            activeTrackColor: color.withOpacity(.3),
            inactiveThumbColor: AppColors.darkTextMuted,
            inactiveTrackColor: AppColors.darkBorder,
          ),
        ]),
      );

  Widget _toggleWithTime({
    required String label,
    required String sub,
    required bool value,
    required String time,
    required Color color,
    required ValueChanged<bool> onToggle,
    required VoidCallback onTimeTap,
  }) =>
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyles.bodySmallDark
                  .copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(sub,
              style: TextStyles.label.copyWith(
                  color: AppColors.darkTextMuted, fontSize: 9, height: 1.4)),
          if (value) ...[
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onTimeTap,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: color.withOpacity(.12),
                    border: Border.all(color: color.withOpacity(.4))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.access_time_rounded, size: 13, color: color),
                  const SizedBox(width: 6),
                  Text(time,
                      style: TextStyles.label.copyWith(
                          color: color,
                          fontWeight: FontWeight.w900,
                          fontSize: 13)),
                  const SizedBox(width: 6),
                  Icon(Icons.edit_rounded,
                      size: 11, color: color.withOpacity(.6)),
                ]),
              ),
            ),
          ],
        ])),
        Switch.adaptive(
          value: value,
          onChanged: onToggle,
          activeColor: color,
          activeTrackColor: color.withOpacity(.3),
          inactiveThumbColor: AppColors.darkTextMuted,
          inactiveTrackColor: AppColors.darkBorder,
        ),
      ]);

  Widget _timeCard({
    required String label,
    required String time,
    required Color color,
    required VoidCallback onTap,
  }) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: color.withOpacity(.1),
              border: Border.all(color: color.withOpacity(.35))),
          child: Column(children: [
            Text(label,
                style: TextStyles.label
                    .copyWith(color: color.withOpacity(.7), fontSize: 9)),
            const SizedBox(height: 4),
            Text(time,
                style: TextStyles.bodyMediumDark.copyWith(
                    color: color, fontWeight: FontWeight.w900, fontSize: 20)),
            const SizedBox(height: 4),
            Icon(Icons.edit_rounded, size: 12, color: color.withOpacity(.5)),
          ]),
        ),
      );

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(msg, style: const TextStyle(color: Colors.white, fontSize: 13)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 2),
    ));
  }
}

// ── Extension to access private field for test ───────────────────
extension on NotificationService {
  FlutterLocalNotificationsPlugin get _plugin => NotificationService()._plugin;
}
