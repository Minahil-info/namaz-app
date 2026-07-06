import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';

// ═══════════════════════════════════════════════════════════════════
//  TRACKER SCREEN
//  Namaz · Duas · Tasbeeh daily tracker with Hive persistence
//
//  HIVE BOXES USED:
//    'tracker_data' → daily JSON records
//    'settings'     → streak info
//
//  DATA FORMAT (per day key = 'yyyy-MM-dd'):
//  {
//    "prayers": {"fajr":true,"dhuhr":false,...},
//    "duasCount": 5,
//    "tasbeehCount": 99,
//    "quranMin": 15
//  }
// ═══════════════════════════════════════════════════════════════════

// ── Namaz list ────────────────────────────────────────────────────
const _prayers = [
  ('fajr', 'Fajr', '🌙', AppColors.fajr),
  ('dhuhr', 'Dhuhr', '☀️', AppColors.dhuhr),
  ('asr', 'Asr', '🌤', AppColors.asr),
  ('maghrib', 'Maghrib', '🌇', AppColors.maghrib),
  ('isha', 'Isha', '🌃', AppColors.isha),
];

class TrackerScreen extends StatefulWidget {
  const TrackerScreen({super.key});
  @override
  State<TrackerScreen> createState() => _TrackerScreenState();
}

class _TrackerScreenState extends State<TrackerScreen>
    with TickerProviderStateMixin {
  // ── Hive ──────────────────────────────────────────────────────
  late Box _box;
  late Box _settings;

  // ── Today's data ──────────────────────────────────────────────
  final Map<String, bool> _prayers5 = {
    'fajr': false,
    'dhuhr': false,
    'asr': false,
    'maghrib': false,
    'isha': false,
  };
  int _duasCount = 0;
  int _tasbeehCount = 0;
  int _quranMin = 0;
  int _streak = 0;
  int _longestStreak = 0;

  // ── Animations ────────────────────────────────────────────────
  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;
  late final AnimationController _entryCtrl;

  // ── Tabs ──────────────────────────────────────────────────────
  int _tab = 0; // 0=Today 1=Weekly 2=Stats

  @override
  void initState() {
    super.initState();

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: .3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600))
      ..forward();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _initHive();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _entryCtrl.dispose();
    super.dispose();
  }

  // ── Hive setup ────────────────────────────────────────────────
  Future<void> _initHive() async {
    _box = await Hive.openBox('tracker_data');
    _settings = await Hive.openBox('settings');
    _loadToday();
    _calcStreaks();
    if (mounted) setState(() {});
  }

  String get _today => DateFormat('yyyy-MM-dd').format(DateTime.now());

  Map<String, dynamic> _dayData(String date) {
    final raw = _box.get(date);
    if (raw == null) return _emptyDay();
    try {
      return Map<String, dynamic>.from(raw as Map);
    } catch (_) {
      return _emptyDay();
    }
  }

  Map<String, dynamic> _emptyDay() => {
        'prayers': {
          'fajr': false,
          'dhuhr': false,
          'asr': false,
          'maghrib': false,
          'isha': false
        },
        'duasCount': 0,
        'tasbeehCount': 0,
        'quranMin': 0,
      };

  void _loadToday() {
    final d = _dayData(_today);
    final p = Map<String, dynamic>.from(d['prayers'] as Map? ?? {});
    for (final k in _prayers5.keys) {
      _prayers5[k] = (p[k] as bool?) ?? false;
    }
    _duasCount = (d['duasCount'] as int?) ?? 0;
    _tasbeehCount = (d['tasbeehCount'] as int?) ?? 0;
    _quranMin = (d['quranMin'] as int?) ?? 0;
  }

  void _saveToday() {
    _box.put(_today, {
      'prayers': Map<String, dynamic>.from(_prayers5),
      'duasCount': _duasCount,
      'tasbeehCount': _tasbeehCount,
      'quranMin': _quranMin,
    });
    _calcStreaks();
  }

  // ── Streak calculation ────────────────────────────────────────
  void _calcStreaks() {
    int streak = 0;
    int longest = 0;
    var date = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final key = DateFormat('yyyy-MM-dd').format(date);
      final d = _dayData(key);
      final p = Map<String, dynamic>.from(d['prayers'] as Map? ?? {});
      final done = p.values.where((v) => v == true).length;
      if (done >= 5) {
        streak++;
        if (streak > longest) longest = streak;
      } else if (i > 0) {
        break; // consecutive streak broken
      }
      date = date.subtract(const Duration(days: 1));
    }

    // All-time longest
    int allLongest = (_settings.get('longestStreak', defaultValue: 0) as int);
    if (streak > allLongest) {
      allLongest = streak;
      _settings.put('longestStreak', allLongest);
    }

    if (mounted) {
      setState(() {
        _streak = streak;
        _longestStreak = allLongest;
      });
    }
  }

  // ── Last 7 days data ─────────────────────────────────────────
  List<Map<String, dynamic>> _last7Days() {
    return List.generate(7, (i) {
      final date = DateTime.now().subtract(Duration(days: 6 - i));
      final key = DateFormat('yyyy-MM-dd').format(date);
      final d = _dayData(key);
      final p = Map<String, dynamic>.from(d['prayers'] as Map? ?? {});
      return {
        'label': DateFormat('EEE').format(date),
        'prayers': p.values.where((v) => v == true).length,
        'duas': (d['duasCount'] as int?) ?? 0,
        'tasbeeh': (d['tasbeehCount'] as int?) ?? 0,
        'quranMin': (d['quranMin'] as int?) ?? 0,
        'isToday': i == 6,
      };
    });
  }

  // ── Actions ───────────────────────────────────────────────────
  void _togglePrayer(String key) {
    HapticFeedback.lightImpact();
    setState(() => _prayers5[key] = !(_prayers5[key] ?? false));
    _saveToday();
  }

  void _incDuas() {
    HapticFeedback.lightImpact();
    setState(() => _duasCount++);
    _saveToday();
  }

  void _incTasbeeh(int amt) {
    HapticFeedback.lightImpact();
    setState(() => _tasbeehCount += amt);
    _saveToday();
  }

  void _incQuran(int min) {
    HapticFeedback.lightImpact();
    setState(() => _quranMin += min);
    _saveToday();
  }

  void _resetToday() {
    showDialog(
        context: context,
        builder: (_) => AlertDialog(
              backgroundColor: AppColors.darkBgCard,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: const Text('Aaj ka Data Reset?',
                  style: TextStyles.heading3Dark),
              content: Text(
                  'Aaj ki namaz, duas aur tasbeeh data hata diya jayega.',
                  style: TextStyles.bodySmallDark
                      .copyWith(color: AppColors.darkTextMuted)),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel',
                        style: TextStyle(color: AppColors.darkTextMuted))),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      for (final k in _prayers5.keys) {
                        _prayers5[k] = false;
                      }
                      _duasCount = _tasbeehCount = _quranMin = 0;
                    });
                    _saveToday();
                  },
                  child: const Text('Reset',
                      style: TextStyle(color: AppColors.error)),
                ),
              ],
            ));
  }

  // ══════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final prayersDone = _prayers5.values.where((v) => v).length;

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_buildHeader(prayersDone)],
        body: Column(children: [
          _buildTabs(),
          Expanded(
              child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _tab == 0
                ? _buildTodayTab(prayersDone)
                : _tab == 1
                    ? _buildWeeklyTab()
                    : _buildStatsTab(),
          )),
        ]),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────
  Widget _buildHeader(int prayersDone) => SliverAppBar(
        backgroundColor: AppColors.darkBg,
        expandedHeight: 180,
        pinned: true,
        floating: false,
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: AppColors.darkTextSecondary, size: 20),
            onPressed: _resetToday,
          ),
        ],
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
                    const Color(0xFF0F0A00),
                    AppColors.darkBg,
                    AppColors.gold.withOpacity(.04 * _glow.value),
                  ])),
              child: SafeArea(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 80, 16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Text('📊', style: TextStyle(fontSize: 26)),
                        const SizedBox(width: 12),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ibadah Tracker',
                                  style: TextStyles.bodyLargeDark.copyWith(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20)),
                              const Text('عبادات کا حساب',
                                  style: TextStyle(
                                      fontFamily: 'AlMajeed',
                                      fontSize: 12,
                                      color: AppColors.gold,
                                      height: 1.5)),
                            ]),
                      ]),
                      const SizedBox(height: 16),
                      // Quick summary row
                      Row(children: [
                        _headerChip('🕌 $prayersDone/5', AppColors.asr,
                            prayersDone == 5),
                        const SizedBox(width: 8),
                        _headerChip(
                            '🤲 $_duasCount', AppColors.gold, _duasCount >= 10),
                        const SizedBox(width: 8),
                        _headerChip('📿 $_tasbeehCount', AppColors.maghrib,
                            _tasbeehCount >= 99),
                        const SizedBox(width: 8),
                        _headerChip('📖 ${_quranMin}min', AppColors.fajr,
                            _quranMin >= 20),
                      ]),
                      const SizedBox(height: 10),
                      if (_streak > 0)
                        Row(children: [
                          const Text('🔥', style: TextStyle(fontSize: 14)),
                          const SizedBox(width: 6),
                          Text('$_streak day streak!',
                              style: TextStyles.label.copyWith(
                                  color: const Color(0xFFFF9060),
                                  fontWeight: FontWeight.w700)),
                        ]),
                    ]),
              )),
            ),
          ),
        ),
      );

  Widget _headerChip(String text, Color c, bool achieved) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: achieved ? c.withOpacity(.2) : AppColors.darkBgCard,
            border: Border.all(
                color: achieved ? c.withOpacity(.6) : AppColors.darkBorder)),
        child: Text(text,
            style: TextStyles.label.copyWith(
                color: achieved ? c : AppColors.darkTextMuted,
                fontWeight: FontWeight.w700,
                fontSize: 10)),
      );

  // ── TABS ──────────────────────────────────────────────────────
  Widget _buildTabs() => Container(
        color: AppColors.darkBg,
        child: Row(children: [
          for (int i = 0; i < 3; i++)
            Expanded(
                child: GestureDetector(
              onTap: () => setState(() => _tab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.fromLTRB(8, 6, 8, 0),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: _tab == i
                        ? AppColors.gold.withOpacity(.15)
                        : Colors.transparent,
                    border: Border.all(
                        color: _tab == i
                            ? AppColors.gold.withOpacity(.4)
                            : AppColors.darkBorder)),
                child: Text(['📅 Aaj', '📊 Weekly', '🏆 Stats'][i],
                    textAlign: TextAlign.center,
                    style: TextStyles.label.copyWith(
                        color: _tab == i
                            ? AppColors.gold
                            : AppColors.darkTextMuted,
                        fontWeight:
                            _tab == i ? FontWeight.w800 : FontWeight.w500,
                        fontSize: 11)),
              ),
            )),
        ]),
      );

  // ══════════════════════════════════════════════════════════════
  // TAB 0 — TODAY
  // ══════════════════════════════════════════════════════════════
  Widget _buildTodayTab(int prayersDone) => ListView(
        key: const ValueKey(0),
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          _buildNamazSection(prayersDone),
          const SizedBox(height: 14),
          _buildDuasSection(),
          const SizedBox(height: 14),
          _buildTasbeehSection(),
          const SizedBox(height: 14),
          _buildQuranSection(),
        ],
      );

  // ── Namaz ─────────────────────────────────────────────────────
  Widget _buildNamazSection(int done) => _sectionCard(
        title: 'Namaz',
        subtitle: '$done / 5 prayers completed today',
        emoji: '🕌',
        color: AppColors.asr,
        child: Column(children: [
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: done / 5,
              minHeight: 6,
              backgroundColor: AppColors.darkBorder,
              valueColor: AlwaysStoppedAnimation(
                  done == 5 ? AppColors.asr : AppColors.gold),
            ),
          ),
          const SizedBox(height: 16),
          // Prayer buttons — 5 in a row
          Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _prayers.map((p) {
                final done5 = _prayers5[p.$1] ?? false;
                return GestureDetector(
                  onTap: () => _togglePrayer(p.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 58,
                    height: 70,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: done5
                          ? LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                  p.$4.withOpacity(.35),
                                  p.$4.withOpacity(.15)
                                ])
                          : null,
                      color: done5 ? null : AppColors.darkBgCardUp,
                      border: Border.all(
                          color: done5
                              ? p.$4.withOpacity(.7)
                              : AppColors.darkBorder,
                          width: done5 ? 1.5 : 1),
                      boxShadow: done5
                          ? [
                              BoxShadow(
                                  color: p.$4.withOpacity(.25), blurRadius: 12)
                            ]
                          : null,
                    ),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(p.$3, style: const TextStyle(fontSize: 18)),
                          const SizedBox(height: 4),
                          Text(p.$2,
                              style: TextStyles.label.copyWith(
                                  color: done5 ? p.$4 : AppColors.darkTextMuted,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Icon(
                            done5
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            size: 14,
                            color: done5 ? p.$4 : AppColors.darkBorder,
                          ),
                        ]),
                  ),
                );
              }).toList()),
          if (done == 5) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(colors: [
                    AppColors.asr.withOpacity(.2),
                    AppColors.asr.withOpacity(.08)
                  ]),
                  border: Border.all(color: AppColors.asr.withOpacity(.4))),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Text('✅', style: TextStyle(fontSize: 16)),
                const SizedBox(width: 8),
                Text('MashaAllah! Aaj ki sari namazein ho gayin! 🎉',
                    style: TextStyles.label.copyWith(
                        color: AppColors.asr,
                        fontWeight: FontWeight.w700,
                        fontSize: 11)),
              ]),
            ),
          ],
        ]),
      );

  // ── Duas ──────────────────────────────────────────────────────
  Widget _buildDuasSection() => _sectionCard(
        title: 'Duas & Azkar',
        subtitle: '$_duasCount parhi — daily goal: 10',
        emoji: '🤲',
        color: AppColors.gold,
        child: Column(children: [
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (_duasCount / 10).clamp(0, 1),
                      minHeight: 6,
                      backgroundColor: AppColors.darkBorder,
                      valueColor: AlwaysStoppedAnimation(
                          _duasCount >= 10 ? AppColors.asr : AppColors.gold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('$_duasCount / 10',
                      style: TextStyles.goldLarge.copyWith(fontSize: 28)),
                  Text('duas parhi',
                      style: TextStyles.label.copyWith(
                          color: AppColors.darkTextMuted, fontSize: 9)),
                ])),
            const SizedBox(width: 16),
            // Counter buttons
            Column(children: [
              _counterBtn('+1', AppColors.gold, () => _incDuas()),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  if (_duasCount > 0) {
                    setState(() => _duasCount--);
                    _saveToday();
                  }
                },
                child: Container(
                  width: 52,
                  height: 36,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.darkBgCardUp,
                      border: Border.all(color: AppColors.darkBorder)),
                  child: const Center(
                      child: Icon(Icons.remove_rounded,
                          size: 16, color: AppColors.darkTextMuted)),
                ),
              ),
            ]),
          ]),
          if (_duasCount >= 10) ...[
            const SizedBox(height: 10),
            _congratsChip(
                'Aaj ki duas mukammal! MashaAllah 🌟', AppColors.gold),
          ],
        ]),
      );

  // ── Tasbeeh ───────────────────────────────────────────────────
  Widget _buildTasbeehSection() => _sectionCard(
        title: 'Tasbeeh',
        subtitle: '$_tasbeehCount dana — goal: 99',
        emoji: '📿',
        color: AppColors.maghrib,
        child: Column(children: [
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  // Circular progress
                  Stack(alignment: Alignment.center, children: [
                    SizedBox(
                      width: 90,
                      height: 90,
                      child: CircularProgressIndicator(
                        value: (_tasbeehCount / 99).clamp(0, 1),
                        strokeWidth: 7,
                        backgroundColor: AppColors.darkBorder,
                        valueColor: AlwaysStoppedAnimation(_tasbeehCount >= 99
                            ? AppColors.asr
                            : AppColors.maghrib),
                      ),
                    ),
                    Column(mainAxisSize: MainAxisSize.min, children: [
                      Text('$_tasbeehCount',
                          style: TextStyles.goldLarge.copyWith(
                              color: AppColors.maghrib,
                              fontSize: 22,
                              fontWeight: FontWeight.w900)),
                      Text('/ 99',
                          style: TextStyles.label.copyWith(
                              color: AppColors.darkTextMuted, fontSize: 9)),
                    ]),
                  ]),
                ])),
            const SizedBox(width: 16),
            Column(children: [
              _counterBtn('+1', AppColors.maghrib, () => _incTasbeeh(1)),
              const SizedBox(height: 8),
              _counterBtn('+11', AppColors.maghrib.withOpacity(.7),
                  () => _incTasbeeh(11)),
              const SizedBox(height: 8),
              _counterBtn('+33', AppColors.gold, () => _incTasbeeh(33)),
            ]),
          ]),
          const SizedBox(height: 12),
          // Tasbih label rows
          Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
            _tasbeehLabel(
                'SubhanAllah', '33', AppColors.asr, _tasbeehCount >= 33),
            _tasbeehLabel(
                'Alhamdulillah', '33', AppColors.gold, _tasbeehCount >= 66),
            _tasbeehLabel(
                'AllahuAkbar', '34', AppColors.maghrib, _tasbeehCount >= 99),
          ]),
          if (_tasbeehCount >= 99) ...[
            const SizedBox(height: 10),
            _congratsChip('MashaAllah! 99 dana mukammal! 🎉', AppColors.asr),
          ],
        ]),
      );

  Widget _tasbeehLabel(String name, String count, Color c, bool done) =>
      Column(children: [
        Text(name,
            style: TextStyles.label.copyWith(
                color: done ? c : AppColors.darkTextMuted,
                fontSize: 9,
                fontWeight: FontWeight.w700)),
        Text('×$count',
            style: TextStyles.label.copyWith(
                color: done ? c : AppColors.darkBorder,
                fontWeight: FontWeight.w900)),
        Icon(done ? Icons.check_circle_rounded : Icons.circle_outlined,
            size: 12, color: done ? c : AppColors.darkBorder),
      ]);

  // ── Quran ─────────────────────────────────────────────────────
  Widget _buildQuranSection() => _sectionCard(
        title: 'Quran Reading',
        subtitle: '$_quranMin minutes today — goal: 20 min',
        emoji: '📖',
        color: AppColors.fajr,
        child: Column(children: [
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (_quranMin / 20).clamp(0, 1),
                      minHeight: 6,
                      backgroundColor: AppColors.darkBorder,
                      valueColor: AlwaysStoppedAnimation(
                          _quranMin >= 20 ? AppColors.asr : AppColors.fajr),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('$_quranMin',
                      style: TextStyles.goldLarge
                          .copyWith(color: AppColors.fajr, fontSize: 30)),
                  Text('minutes',
                      style: TextStyles.label.copyWith(
                          color: AppColors.darkTextMuted, fontSize: 9)),
                ])),
            const SizedBox(width: 16),
            Column(children: [
              _counterBtn('+5 min', AppColors.fajr, () => _incQuran(5)),
              const SizedBox(height: 8),
              _counterBtn('+10 min', AppColors.fajr.withOpacity(.7),
                  () => _incQuran(10)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  if (_quranMin >= 5) {
                    setState(() => _quranMin -= 5);
                    _saveToday();
                  }
                },
                child: Container(
                  width: 80,
                  height: 36,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.darkBgCardUp,
                      border: Border.all(color: AppColors.darkBorder)),
                  child: Center(
                      child: Text('-5 min',
                          style: TextStyles.label.copyWith(
                              color: AppColors.darkTextMuted, fontSize: 10))),
                ),
              ),
            ]),
          ]),
          if (_quranMin >= 20) ...[
            const SizedBox(height: 10),
            _congratsChip(
                'Aaj ka Quran goal complete! BarakAllah 📖', AppColors.fajr),
          ],
        ]),
      );

  // ══════════════════════════════════════════════════════════════
  // TAB 1 — WEEKLY
  // ══════════════════════════════════════════════════════════════
  Widget _buildWeeklyTab() {
    final days = _last7Days();
    return ListView(
      key: const ValueKey(1),
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        _buildWeeklyPrayerChart(days),
        const SizedBox(height: 14),
        _buildWeeklyOtherChart(days),
        const SizedBox(height: 14),
        _buildWeeklySummary(days),
      ],
    );
  }

  Widget _buildWeeklyPrayerChart(List<Map<String, dynamic>> days) =>
      _sectionCard(
        title: 'Weekly Namaz',
        subtitle: 'Last 7 days ki namazein',
        emoji: '🕌',
        color: AppColors.asr,
        child: Column(children: [
          SizedBox(
            height: 120,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: days.map((d) {
                final count = (d['prayers'] as int);
                final pct = count / 5.0;
                final isT = d['isToday'] as bool;
                return Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('$count',
                          style: TextStyles.label.copyWith(
                              color: isT
                                  ? AppColors.gold
                                  : AppColors.darkTextMuted,
                              fontSize: 9,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        width: 28,
                        height: (pct * 80).clamp(4, 80),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: count == 5
                                  ? [
                                      AppColors.asr,
                                      AppColors.asr.withOpacity(.5)
                                    ]
                                  : isT
                                      ? [
                                          AppColors.gold,
                                          AppColors.gold.withOpacity(.5)
                                        ]
                                      : [
                                          AppColors.darkBgCardUp,
                                          AppColors.darkBorder
                                        ],
                            ),
                            border: Border.all(
                                color: isT
                                    ? AppColors.gold.withOpacity(.5)
                                    : Colors.transparent)),
                      ),
                      const SizedBox(height: 6),
                      Text(d['label'] as String,
                          style: TextStyles.label.copyWith(
                              color: isT
                                  ? AppColors.gold
                                  : AppColors.darkTextMuted,
                              fontSize: 9)),
                    ]);
              }).toList(),
            ),
          ),
        ]),
      );

  Widget _buildWeeklyOtherChart(List<Map<String, dynamic>> days) =>
      _sectionCard(
        title: 'Duas · Tasbeeh · Quran',
        subtitle: 'Pichle 7 din ka overview',
        emoji: '📊',
        color: AppColors.gold,
        child: Column(
          children: days.map((d) {
            final isT = d['isToday'] as bool;
            final label = d['label'] as String;
            final duas = d['duas'] as int;
            final tsb = d['tasbeeh'] as int;
            final qmin = d['quranMin'] as int;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(children: [
                SizedBox(
                    width: 28,
                    child: Text(label,
                        style: TextStyles.label.copyWith(
                            color:
                                isT ? AppColors.gold : AppColors.darkTextMuted,
                            fontSize: 9,
                            fontWeight:
                                isT ? FontWeight.w800 : FontWeight.w500))),
                const SizedBox(width: 8),
                Expanded(
                    child: Column(children: [
                  _miniBar('🤲', duas, 10, AppColors.gold),
                  const SizedBox(height: 3),
                  _miniBar('📿', tsb, 99, AppColors.maghrib),
                  const SizedBox(height: 3),
                  _miniBar('📖', qmin, 20, AppColors.fajr),
                ])),
              ]),
            );
          }).toList(),
        ),
      );

  Widget _miniBar(String emoji, int val, int max, Color c) => Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 10)),
        const SizedBox(width: 4),
        Expanded(
            child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: (val / max).clamp(0, 1),
            minHeight: 5,
            backgroundColor: AppColors.darkBorder,
            valueColor: AlwaysStoppedAnimation(val >= max ? AppColors.asr : c),
          ),
        )),
        const SizedBox(width: 4),
        Text('$val',
            style: TextStyles.label.copyWith(
                color: val >= max ? AppColors.asr : AppColors.darkTextMuted,
                fontSize: 8,
                fontWeight: FontWeight.w700)),
      ]);

  Widget _buildWeeklySummary(List<Map<String, dynamic>> days) {
    final totalPrayers = days.fold<int>(0, (s, d) => s + (d['prayers'] as int));
    final totalDuas = days.fold<int>(0, (s, d) => s + (d['duas'] as int));
    final totalTasbeeh = days.fold<int>(0, (s, d) => s + (d['tasbeeh'] as int));
    final totalQuranMin =
        days.fold<int>(0, (s, d) => s + (d['quranMin'] as int));
    final perfectDays = days.where((d) => (d['prayers'] as int) == 5).length;

    return _sectionCard(
      title: '7 Din ka Khulasa',
      subtitle: 'Hafte bhar ki ibadah',
      emoji: '📋',
      color: AppColors.isha,
      child: Column(children: [
        Row(children: [
          _statBox('$totalPrayers', '35', 'Namazein', AppColors.asr),
          const SizedBox(width: 10),
          _statBox('$perfectDays', '7', 'Perfect Days', AppColors.gold),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _statBox('$totalDuas', '70', 'Duas', AppColors.gold),
          const SizedBox(width: 10),
          _statBox('$totalTasbeeh', '693', 'Tasbeeh', AppColors.maghrib),
        ]),
        const SizedBox(height: 10),
        _statBox('${totalQuranMin}min', '140min', 'Quran Time', AppColors.fajr,
            full: true),
      ]),
    );
  }

  Widget _statBox(String val, String target, String label, Color c,
      {bool full = false}) {
    final Widget box = Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: c.withOpacity(.08),
          border: Border.all(color: c.withOpacity(.25))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(val,
            style: TextStyles.goldLarge
                .copyWith(color: c, fontSize: 22, fontWeight: FontWeight.w900)),
        Text('of $target',
            style: TextStyles.label
                .copyWith(color: c.withOpacity(.6), fontSize: 8)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyles.label
                .copyWith(color: AppColors.darkTextMuted, fontSize: 9)),
      ]),
    );
    return full
        ? SizedBox(width: double.infinity, child: box)
        : Expanded(child: box);
  }

  // ══════════════════════════════════════════════════════════════
  // TAB 2 — STATS
  // ══════════════════════════════════════════════════════════════
  Widget _buildStatsTab() => ListView(
        key: const ValueKey(2),
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
        children: [
          // Streak card
          _buildStreakCard(),
          const SizedBox(height: 14),
          // Achievements
          _buildAchievements(),
          const SizedBox(height: 14),
          // Monthly overview placeholder
          _buildMonthlyNote(),
        ],
      );

  Widget _buildStreakCard() => AnimatedBuilder(
        animation: _glow,
        builder: (_, __) => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1C0E00),
                    AppColors.darkBgCard,
                    Color(0xFF0F0A00),
                  ]),
              border: Border.all(color: AppColors.gold.withOpacity(.4)),
              boxShadow: [
                BoxShadow(
                    color: AppColors.gold.withOpacity(.08 * _glow.value),
                    blurRadius: 20)
              ]),
          child: Column(children: [
            Row(children: [
              const Text('🔥', style: TextStyle(fontSize: 32)),
              const SizedBox(width: 14),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Current Streak',
                    style: TextStyles.label.copyWith(
                        color: AppColors.darkTextMuted, fontSize: 10)),
                Text('$_streak ${_streak == 1 ? "Din" : "Din"}',
                    style: TextStyles.goldLarge.copyWith(
                        color: const Color(0xFFFF9060),
                        fontSize: 28,
                        fontWeight: FontWeight.w900)),
              ]),
              const Spacer(),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Best Streak',
                    style: TextStyles.label.copyWith(
                        color: AppColors.darkTextMuted, fontSize: 10)),
                Text('$_longestStreak din',
                    style: TextStyles.bodyMediumDark.copyWith(
                        color: AppColors.gold, fontWeight: FontWeight.w800)),
              ]),
            ]),
            const SizedBox(height: 16),
            Text('5 sari namazein parho — streak barhe!',
                style: TextStyles.label.copyWith(
                    color: AppColors.darkTextMuted,
                    fontSize: 10,
                    fontStyle: FontStyle.italic)),
          ]),
        ),
      );

  Widget _buildAchievements() => _sectionCard(
        title: 'Achievements',
        subtitle: 'Aap ne kya hasil kiya',
        emoji: '🏆',
        color: AppColors.gold,
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _achievement('🌟 First Prayer', _prayers5.values.any((v) => v)),
            _achievement('🕌 5/5 Namaz', _prayers5.values.every((v) => v)),
            _achievement('📿 99 Tasbeeh', _tasbeehCount >= 99),
            _achievement('🤲 10 Duas', _duasCount >= 10),
            _achievement('📖 20min Quran', _quranMin >= 20),
            _achievement('🔥 3-Day Streak', _streak >= 3),
            _achievement('⭐ 7-Day Streak', _streak >= 7),
            _achievement('🏅 30-Day Streak', _streak >= 30),
          ],
        ),
      );

  Widget _achievement(String label, bool earned) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: earned
                ? AppColors.gold.withOpacity(.12)
                : AppColors.darkBgCardUp,
            border: Border.all(
                color: earned
                    ? AppColors.gold.withOpacity(.4)
                    : AppColors.darkBorder)),
        child: Text(label,
            style: TextStyles.label.copyWith(
                color: earned ? AppColors.gold : AppColors.darkTextMuted,
                fontWeight: earned ? FontWeight.w800 : FontWeight.w400,
                fontSize: 10)),
      );

  Widget _buildMonthlyNote() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.darkBgCard,
            border: Border.all(color: AppColors.darkBorder)),
        child: Row(children: [
          const Text('📅', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Monthly Stats',
                    style: TextStyles.bodyMediumDark
                        .copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('Abhi development mein hai — jald aayega inshAllah!',
                    style: TextStyles.bodySmallDark.copyWith(
                        color: AppColors.darkTextMuted,
                        fontSize: 11,
                        height: 1.5)),
              ])),
        ]),
      );

  // ── Helpers ───────────────────────────────────────────────────
  Widget _sectionCard({
    required String title,
    required String subtitle,
    required String emoji,
    required Color color,
    required Widget child,
  }) =>
      Container(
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
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: TextStyles.bodyMediumDark
                          .copyWith(fontWeight: FontWeight.w800, fontSize: 15)),
                  Text(subtitle,
                      style: TextStyles.label.copyWith(
                          color: AppColors.darkTextMuted, fontSize: 9)),
                ])),
          ]),
          Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              height: 1,
              color: AppColors.darkBorder),
          child,
        ]),
      );

  Widget _counterBtn(String label, Color c, VoidCallback fn) => GestureDetector(
        onTap: fn,
        child: Container(
          width: 80,
          height: 38,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                  colors: [c.withOpacity(.3), c.withOpacity(.15)]),
              border: Border.all(color: c.withOpacity(.5))),
          child: Center(
              child: Text(label,
                  style: TextStyles.label.copyWith(
                      color: c, fontWeight: FontWeight.w900, fontSize: 12))),
        ),
      );

  Widget _congratsChip(String msg, Color c) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: c.withOpacity(.1),
            border: Border.all(color: c.withOpacity(.35))),
        child: Text(msg,
            style: TextStyles.label
                .copyWith(color: c, fontWeight: FontWeight.w700, fontSize: 10),
            textAlign: TextAlign.center),
      );
}
