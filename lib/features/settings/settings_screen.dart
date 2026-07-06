import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';

// ═══════════════════════════════════════════════════════════════════
//  SETTINGS SCREEN
//  Dark/Light mode toggle (real — via ValueNotifier passed from main)
//  All user-configurable preferences
//  About section
//
//  DEPENDENCIES:
//    hive_flutter: ^1.1.0
//    url_launcher:  ^6.2.0   ← add to pubspec
//
//  HIVE BOX: 'settings'
//  KEYS:
//    'themeMode'        → 'dark' | 'light' | 'system'
//    'language'         → 'en' | 'ur'
//    'arabicFont'       → 'AlMajeed' | 'Amiri' | 'Nastaliq'
//    'arabicFontSize'   → double (18.0–34.0)
//    'showTranslit'     → bool
//    'showUrdu'         → bool
//    'dailyQuranGoal'   → int (minutes, 10–60)
//    'dailyDuaGoal'     → int (5–30)
//    'dailyTasbeehGoal' → int (33/66/99/200)
//    'vibrateOnTasbeeh' → bool
//    'hapticFeedback'   → bool
//    'prayerCalculation'→ 'Karachi' | 'ISNA' | 'MWL' | 'Egypt'
//    'madhab'           → 'Hanafi' | 'Shafi'
//    'hijriAdjust'      → int (-2..+2)
//    'autoNightMode'    → bool
//    'textScale'        → double (0.85–1.30)
//
//  HOW TO USE themeMode in main.dart:
//    final themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.dark);
//    MaterialApp(
//      themeMode: themeModeNotifier.value,
//      ...
//    )
//    Pass themeModeNotifier to SettingsScreen.
// ═══════════════════════════════════════════════════════════════════

class SettingsScreen extends StatefulWidget {
  /// Pass the app-level notifier so toggling theme here
  /// immediately changes the whole app's appearance.
  final ValueNotifier<ThemeMode>? themeModeNotifier;

  const SettingsScreen({super.key, this.themeModeNotifier});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  // ── Hive ──────────────────────────────────────────────────────
  late Box _box;
  bool _hiveReady = false;

  // ── Settings state ────────────────────────────────────────────
  String _themeMode = 'dark';
  String _language = 'ur';
  String _arabicFont = 'AlMajeed';
  double _arabicFontSize = 22.0;
  bool _showTranslit = true;
  bool _showUrdu = true;
  int _dailyQuranGoal = 20;
  int _dailyDuaGoal = 10;
  int _dailyTasbeehGoal = 99;
  bool _vibrateOnTasbeeh = true;
  bool _hapticFeedback = true;
  String _prayerCalc = 'Karachi';
  String _madhab = 'Hanafi';
  int _hijriAdjust = 0;
  bool _autoNightMode = false;
  double _textScale = 1.0;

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

    _initHive();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    super.dispose();
  }

  Future<void> _initHive() async {
    _box = await Hive.openBox('settings');
    _loadAll();
    if (mounted) setState(() => _hiveReady = true);
  }

  void _loadAll() {
    _themeMode = _box.get('themeMode', defaultValue: 'dark') as String;
    _language = _box.get('language', defaultValue: 'ur') as String;
    _arabicFont = _box.get('arabicFont', defaultValue: 'AlMajeed') as String;
    _arabicFontSize =
        (_box.get('arabicFontSize', defaultValue: 22.0) as num).toDouble();
    _showTranslit = _box.get('showTranslit', defaultValue: true) as bool;
    _showUrdu = _box.get('showUrdu', defaultValue: true) as bool;
    _dailyQuranGoal = _box.get('dailyQuranGoal', defaultValue: 20) as int;
    _dailyDuaGoal = _box.get('dailyDuaGoal', defaultValue: 10) as int;
    _dailyTasbeehGoal = _box.get('dailyTasbeehGoal', defaultValue: 99) as int;
    _vibrateOnTasbeeh =
        _box.get('vibrateOnTasbeeh', defaultValue: true) as bool;
    _hapticFeedback = _box.get('hapticFeedback', defaultValue: true) as bool;
    _prayerCalc =
        _box.get('prayerCalculation', defaultValue: 'Karachi') as String;
    _madhab = _box.get('madhab', defaultValue: 'Hanafi') as String;
    _hijriAdjust = _box.get('hijriAdjust', defaultValue: 0) as int;
    _autoNightMode = _box.get('autoNightMode', defaultValue: false) as bool;
    _textScale = (_box.get('textScale', defaultValue: 1.0) as num).toDouble();
  }

  void _save(String key, dynamic value) {
    _box.put(key, value);
  }

  // ── Theme change — affects whole app ─────────────────────────
  void _changeTheme(String mode) {
    setState(() => _themeMode = mode);
    _save('themeMode', mode);

    final notifier = widget.themeModeNotifier;
    if (notifier != null) {
      notifier.value = switch (mode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      };
    }

    // If auto night mode was on, respect user's manual choice
    if (_autoNightMode) {
      setState(() => _autoNightMode = false);
      _save('autoNightMode', false);
    }
  }

  // ── Reset all data ────────────────────────────────────────────
  void _confirmResetData() => showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: AppColors.darkBgCard,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title:
              const Text('Sara Data Delete?', style: TextStyles.heading3Dark),
          content: Text(
              'Tracker, favorites, settings — sab kuch hata diya jayega. Yeh wapas nahi aayega.',
              style: TextStyles.bodySmallDark
                  .copyWith(color: AppColors.darkTextMuted, height: 1.5)),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel',
                    style: TextStyle(color: AppColors.darkTextMuted))),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await Hive.deleteFromDisk();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('✅ Sab kuch reset ho gaya'),
                    backgroundColor: AppColors.asr,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.all(16),
                  ));
                }
              },
              child: const Text('Delete All',
                  style: TextStyle(
                      color: AppColors.error, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );

  Future<void> _launchUrl(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('URL open nahi ho saka: $url'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ));
      }
    }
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
            SliverToBoxAdapter(child: _buildThemeSection()),
            SliverToBoxAdapter(child: _buildDisplaySection()),
            SliverToBoxAdapter(child: _buildPrayerSection()),
            SliverToBoxAdapter(child: _buildGoalsSection()),
            SliverToBoxAdapter(child: _buildFeedbackSection()),
            SliverToBoxAdapter(child: _buildAboutSection()),
            SliverToBoxAdapter(child: _buildDangerSection()),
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
        floating: false,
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
                    const Color(0xFF0F0A00),
                    AppColors.darkBg,
                    AppColors.gold.withOpacity(.03 * _glow.value),
                  ])),
              child: SafeArea(
                  child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Text('⚙️', style: TextStyle(fontSize: 26)),
                        const SizedBox(width: 12),
                        Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Settings',
                                  style: TextStyles.bodyLargeDark.copyWith(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20)),
                              const Text('ترتیبات',
                                  style: TextStyle(
                                      fontFamily: 'AlMajeed',
                                      fontSize: 12,
                                      color: AppColors.gold,
                                      height: 1.5)),
                            ]),
                        const Spacer(),
                        // Current theme badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              color: AppColors.darkBgCard,
                              border: Border.all(color: AppColors.darkBorder)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Text(
                                _themeMode == 'dark'
                                    ? '🌙'
                                    : _themeMode == 'light'
                                        ? '☀️'
                                        : '📱',
                                style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 5),
                            Text(
                                _themeMode == 'dark'
                                    ? 'Dark'
                                    : _themeMode == 'light'
                                        ? 'Light'
                                        : 'System',
                                style: TextStyles.label.copyWith(
                                    color: AppColors.gold,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ]),
                    ]),
              )),
            ),
          ),
        ),
      );

  // ══════════════════════════════════════════════════════════════
  // SECTION: THEME
  // ══════════════════════════════════════════════════════════════
  Widget _buildThemeSection() => _section(
        title: 'Appearance',
        emoji: '🎨',
        color: AppColors.gold,
        children: [
          // ── Dark / Light / System toggle ──────────────────────────
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _label('Theme Mode'),
              const SizedBox(height: 10),
              Row(children: [
                for (final opt in [
                  ('dark', '🌙', 'Dark'),
                  ('light', '☀️', 'Light'),
                  ('system', '📱', 'System'),
                ])
                  Expanded(
                      child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => _changeTheme(opt.$1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: _themeMode == opt.$1
                                ? LinearGradient(colors: [
                                    AppColors.gold.withOpacity(.3),
                                    AppColors.gold.withOpacity(.1)
                                  ])
                                : null,
                            color: _themeMode == opt.$1
                                ? null
                                : AppColors.darkBgCardUp,
                            border: Border.all(
                                color: _themeMode == opt.$1
                                    ? AppColors.gold.withOpacity(.6)
                                    : AppColors.darkBorder,
                                width: _themeMode == opt.$1 ? 1.5 : 1)),
                        child: Column(children: [
                          Text(opt.$2, style: const TextStyle(fontSize: 20)),
                          const SizedBox(height: 4),
                          Text(opt.$3,
                              style: TextStyles.label.copyWith(
                                  color: _themeMode == opt.$1
                                      ? AppColors.gold
                                      : AppColors.darkTextMuted,
                                  fontWeight: _themeMode == opt.$1
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  fontSize: 10)),
                        ]),
                      ),
                    ),
                  )),
              ]),
            ]),
          ),

          // ── Auto night mode ───────────────────────────────────────
          _toggle(
            label: 'Auto Night Mode',
            sub: 'Maghrib ke baad dark, Fajr ke baad light',
            value: _autoNightMode,
            color: AppColors.isha,
            onChanged: (v) {
              setState(() => _autoNightMode = v);
              _save('autoNightMode', v);
              if (v) {
                // Apply logic based on current time
                final h = DateTime.now().hour;
                final isDark = h >= 18 || h < 5;
                _changeTheme(isDark ? 'dark' : 'light');
              }
            },
          ),

          // ── Text Scale ────────────────────────────────────────────
          _sliderRow(
            label: 'Text Size',
            sub: '${(_textScale * 100).round()}%',
            value: _textScale,
            min: 0.85,
            max: 1.30,
            divisions: 9,
            color: AppColors.gold,
            onChanged: (v) {
              setState(() => _textScale = v);
              _save('textScale', v);
            },
          ),
        ],
      );

  // ══════════════════════════════════════════════════════════════
  // SECTION: DISPLAY
  // ══════════════════════════════════════════════════════════════
  Widget _buildDisplaySection() => _section(
        title: 'Display & Language',
        emoji: '🔤',
        color: AppColors.fajr,
        children: [
          // ── Language ──────────────────────────────────────────────
          _dropdownRow(
            label: 'App Language',
            sub: 'Interface ki zaban',
            value: _language,
            color: AppColors.fajr,
            options: const [('en', '🇬🇧 English'), ('ur', '🇵🇰 Urdu')],
            onChanged: (v) {
              setState(() => _language = v!);
              _save('language', v);
              // TODO: trigger locale change via your localization provider
            },
          ),

          const SizedBox(height: 12),

          // ── Arabic Font ───────────────────────────────────────────
          _dropdownRow(
            label: 'Arabic Font',
            sub: 'Quran & duas font',
            value: _arabicFont,
            color: AppColors.gold,
            options: const [
              ('AlMajeed', 'Al Majeed — قرآنی'),
              ('Amiri', 'Amiri — امیری'),
              ('Nastaliq', 'Nastaliq — نستعلیق'),
            ],
            onChanged: (v) {
              setState(() => _arabicFont = v!);
              _save('arabicFont', v);
            },
          ),

          const SizedBox(height: 12),

          // ── Arabic font size ──────────────────────────────────────
          _sliderRow(
            label: 'Arabic Font Size',
            sub: '${_arabicFontSize.round()}px',
            value: _arabicFontSize,
            min: 16,
            max: 36,
            divisions: 10,
            color: AppColors.gold,
            onChanged: (v) {
              setState(() => _arabicFontSize = v);
              _save('arabicFontSize', v);
            },
          ),

          // Arabic preview
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: AppColors.darkBgGold,
                border: Border.all(color: AppColors.darkBorderGold)),
            child: Text(
              'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
              style: TextStyle(
                  fontFamily: _arabicFont,
                  fontSize: _arabicFontSize,
                  color: AppColors.goldLight,
                  height: 1.8),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 14),

          _toggle(
            label: 'Transliteration',
            sub: 'Roman Urdu mein pronunciation',
            value: _showTranslit,
            color: AppColors.asr,
            onChanged: (v) {
              setState(() => _showTranslit = v);
              _save('showTranslit', v);
            },
          ),

          _toggle(
            label: 'Urdu Translation',
            sub: 'Har dua ke neeche Urdu',
            value: _showUrdu,
            color: AppColors.asr,
            onChanged: (v) {
              setState(() => _showUrdu = v);
              _save('showUrdu', v);
            },
          ),
        ],
      );

  // ══════════════════════════════════════════════════════════════
  // SECTION: PRAYER
  // ══════════════════════════════════════════════════════════════
  Widget _buildPrayerSection() => _section(
        title: 'Namaz Settings',
        emoji: '🕌',
        color: AppColors.asr,
        children: [
          _dropdownRow(
            label: 'Prayer Calculation',
            sub: 'Namaz awqat ka tariqa',
            value: _prayerCalc,
            color: AppColors.asr,
            options: const [
              ('Karachi', '🇵🇰 Karachi (Hanafi)'),
              ('ISNA', '🇺🇸 ISNA'),
              ('MWL', '🌍 Muslim World League'),
              ('Egypt', '🇪🇬 Egypt'),
            ],
            onChanged: (v) {
              setState(() => _prayerCalc = v!);
              _save('prayerCalculation', v);
            },
          ),

          const SizedBox(height: 12),

          _dropdownRow(
            label: 'Madhab',
            sub: 'Asr prayer calculation',
            value: _madhab,
            color: AppColors.gold,
            options: const [
              ('Hanafi', 'Hanafi'),
              ('Shafi', 'Shafi / Maliki / Hanbali'),
            ],
            onChanged: (v) {
              setState(() => _madhab = v!);
              _save('madhab', v);
            },
          ),

          const SizedBox(height: 14),

          // Hijri adjustment
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _label('Hijri Date Adjustment'),
            const SizedBox(height: 4),
            Text('${_hijriAdjust >= 0 ? "+" : ""}$_hijriAdjust din',
                style: TextStyles.label.copyWith(
                    color: AppColors.gold, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Row(children: [
              for (final adj in [-2, -1, 0, 1, 2])
                Expanded(
                    child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: GestureDetector(
                    onTap: () {
                      setState(() => _hijriAdjust = adj);
                      _save('hijriAdjust', adj);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: _hijriAdjust == adj
                              ? AppColors.asr.withOpacity(.2)
                              : AppColors.darkBgCardUp,
                          border: Border.all(
                              color: _hijriAdjust == adj
                                  ? AppColors.asr.withOpacity(.6)
                                  : AppColors.darkBorder)),
                      child: Text('${adj >= 0 ? "+" : ""}$adj',
                          textAlign: TextAlign.center,
                          style: TextStyles.label.copyWith(
                              color: _hijriAdjust == adj
                                  ? AppColors.asr
                                  : AppColors.darkTextMuted,
                              fontWeight: _hijriAdjust == adj
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              fontSize: 11)),
                    ),
                  ),
                )),
            ]),
          ]),
        ],
      );

  // ══════════════════════════════════════════════════════════════
  // SECTION: GOALS
  // ══════════════════════════════════════════════════════════════
  Widget _buildGoalsSection() => _section(
        title: 'Daily Goals',
        emoji: '🎯',
        color: AppColors.maghrib,
        children: [
          _sliderRow(
            label: 'Quran Goal',
            sub: '$_dailyQuranGoal minutes',
            value: _dailyQuranGoal.toDouble(),
            min: 5,
            max: 60,
            divisions: 11,
            color: AppColors.fajr,
            onChanged: (v) {
              setState(() => _dailyQuranGoal = v.round());
              _save('dailyQuranGoal', v.round());
            },
          ),
          _sliderRow(
            label: 'Daily Duas Goal',
            sub: '$_dailyDuaGoal duas',
            value: _dailyDuaGoal.toDouble(),
            min: 5,
            max: 30,
            divisions: 5,
            color: AppColors.gold,
            onChanged: (v) {
              setState(() => _dailyDuaGoal = v.round());
              _save('dailyDuaGoal', v.round());
            },
          ),
          _dropdownRow(
            label: 'Tasbeeh Goal',
            sub: 'Daily target',
            value: _dailyTasbeehGoal.toString(),
            color: AppColors.maghrib,
            options: const [
              ('33', '33 dana'),
              ('66', '66 dana'),
              ('99', '99 dana (Sunnah)'),
              ('200', '200 dana'),
            ],
            onChanged: (v) {
              setState(() => _dailyTasbeehGoal = int.parse(v!));
              _save('dailyTasbeehGoal', int.parse(v!));
            },
          ),
        ],
      );

  // ══════════════════════════════════════════════════════════════
  // SECTION: FEEDBACK
  // ══════════════════════════════════════════════════════════════
  Widget _buildFeedbackSection() => _section(
        title: 'Sound & Feedback',
        emoji: '📳',
        color: AppColors.isha,
        children: [
          _toggle(
            label: 'Haptic Feedback',
            sub: 'Buttons daba kar mehsoos karo',
            value: _hapticFeedback,
            color: AppColors.isha,
            onChanged: (v) {
              setState(() => _hapticFeedback = v);
              _save('hapticFeedback', v);
              if (v) HapticFeedback.mediumImpact();
            },
          ),
          _toggle(
            label: 'Tasbeeh Vibration',
            sub: 'Har dana par vibration',
            value: _vibrateOnTasbeeh,
            color: AppColors.isha,
            onChanged: (v) {
              setState(() => _vibrateOnTasbeeh = v);
              _save('vibrateOnTasbeeh', v);
            },
          ),
        ],
      );

  // ══════════════════════════════════════════════════════════════
  // SECTION: ABOUT
  // ══════════════════════════════════════════════════════════════
  Widget _buildAboutSection() => _section(
        title: 'About Deen Connect',
        emoji: '🕌',
        color: AppColors.gold,
        children: [
          // App info card
          AnimatedBuilder(
            animation: _glow,
            builder: (_, __) => Container(
              padding: const EdgeInsets.all(18),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppColors.gold.withOpacity(.12 * _glow.value),
                        AppColors.darkBgGold,
                      ]),
                  border: Border.all(color: AppColors.gold.withOpacity(.35))),
              child: Row(children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        AppColors.gold.withOpacity(.3),
                        AppColors.darkBgCard
                      ]),
                      border: Border.all(
                          color: AppColors.gold.withOpacity(.5), width: 1.5)),
                  child: const Center(
                      child: Text('☪️', style: TextStyle(fontSize: 24))),
                ),
                const SizedBox(width: 16),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Deen Connect',
                          style: TextStyles.bodyLargeDark.copyWith(
                              fontWeight: FontWeight.w900,
                              color: AppColors.gold)),
                      Text('v1.0.0 · Build 2025',
                          style: TextStyles.label.copyWith(
                              color: AppColors.darkTextMuted, fontSize: 10)),
                      const SizedBox(height: 4),
                      Text(
                          'Musalmano ka digital saathi — namaz, quran, duas, tasbeeh aur zyada.',
                          style: TextStyles.label.copyWith(
                              color: AppColors.darkTextSecondary,
                              fontSize: 9,
                              height: 1.4)),
                    ])),
              ]),
            ),
          ),

          // Links
          _aboutTile('⭐ App ko Rate Karo', 'Play Store / App Store',
              AppColors.gold, () => _launchUrl('https://play.google.com')),
          _aboutTile(
              '📧 Feedback Bhejo',
              'deenconnect@example.com',
              AppColors.fajr,
              () => _launchUrl('mailto:deenconnect@example.com')),
          _aboutTile('🌐 Website', 'www.deenconnect.app', AppColors.asr,
              () => _launchUrl('https://deenconnect.app')),
          _aboutTile(
              '📋 Privacy Policy',
              'Apni privacy ki hifazat',
              AppColors.isha,
              () => _launchUrl('https://deenconnect.app/privacy')),
          _aboutTile(
              '📜 Terms of Service',
              'Shartein aur qawaneen',
              AppColors.maghrib,
              () => _launchUrl('https://deenconnect.app/terms')),

          const SizedBox(height: 8),
          Center(
              child: Text('Made with 🤍 for the Ummah\nسبحان الله وبحمده',
                  style: TextStyles.label.copyWith(
                      color: AppColors.darkTextMuted,
                      height: 1.6,
                      fontSize: 10),
                  textAlign: TextAlign.center)),
        ],
      );

  Widget _aboutTile(String title, String sub, Color c, VoidCallback fn) =>
      GestureDetector(
        onTap: fn,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.darkBgCardUp,
              border: Border.all(color: AppColors.darkBorder)),
          child: Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(title,
                      style: TextStyles.bodySmallDark
                          .copyWith(fontWeight: FontWeight.w700)),
                  Text(sub,
                      style: TextStyles.label.copyWith(
                          color: AppColors.darkTextMuted, fontSize: 9)),
                ])),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: c.withOpacity(.6)),
          ]),
        ),
      );

  // ══════════════════════════════════════════════════════════════
  // SECTION: DANGER ZONE
  // ══════════════════════════════════════════════════════════════
  Widget _buildDangerSection() => _section(
        title: 'Data Management',
        emoji: '🗄️',
        color: AppColors.error,
        children: [
          _aboutTile('📤 Data Export', 'Apna data backup lo', AppColors.asr,
              () => _showSnack('Export feature jald aayega!', AppColors.asr)),
          _aboutTile('📥 Data Import', 'Backup se restore karo', AppColors.fajr,
              () => _showSnack('Import feature jald aayega!', AppColors.fajr)),
          GestureDetector(
            onTap: _confirmResetData,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.error.withOpacity(.08),
                  border: Border.all(color: AppColors.error.withOpacity(.4))),
              child: Row(children: [
                const Text('🗑️', style: TextStyle(fontSize: 18)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('Reset All Data',
                          style: TextStyles.bodySmallDark.copyWith(
                              color: AppColors.error,
                              fontWeight: FontWeight.w800)),
                      Text('Tracker, favorites, settings — sab hata dega',
                          style: TextStyles.label.copyWith(
                              color: AppColors.error.withOpacity(.6),
                              fontSize: 9)),
                    ])),
                Icon(Icons.warning_rounded,
                    size: 16, color: AppColors.error.withOpacity(.7)),
              ]),
            ),
          ),
        ],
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
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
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
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: TextStyles.bodySmallDark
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

  Widget _sliderRow({
    required String label,
    required String sub,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required Color color,
    required ValueChanged<double> onChanged,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(
                child: Text(label,
                    style: TextStyles.bodySmallDark
                        .copyWith(fontWeight: FontWeight.w700))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: color.withOpacity(.12),
                  border: Border.all(color: color.withOpacity(.3))),
              child: Text(sub,
                  style: TextStyles.label.copyWith(
                      color: color, fontWeight: FontWeight.w800, fontSize: 10)),
            ),
          ]),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              activeTrackColor: color,
              inactiveTrackColor: AppColors.darkBorder,
              thumbColor: color,
              overlayColor: color.withOpacity(.1),
              valueIndicatorColor: color,
            ),
            child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged),
          ),
        ]),
      );

  Widget _dropdownRow<T>({
    required String label,
    required String sub,
    required T value,
    required Color color,
    required List<(T, String)> options,
    required ValueChanged<T?> onChanged,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(children: [
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: TextStyles.bodySmallDark
                        .copyWith(fontWeight: FontWeight.w700)),
                Text(sub,
                    style: TextStyles.label
                        .copyWith(color: AppColors.darkTextMuted, fontSize: 9)),
              ])),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppColors.darkBgCardUp,
                border: Border.all(color: color.withOpacity(.4))),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<T>(
                value: value,
                dropdownColor: AppColors.darkBgCard,
                style: TextStyles.label.copyWith(
                    color: color, fontWeight: FontWeight.w700, fontSize: 10),
                icon: Icon(Icons.expand_more_rounded,
                    size: 16, color: color.withOpacity(.7)),
                items: options
                    .map((o) => DropdownMenuItem<T>(
                          value: o.$1,
                          child: Text(o.$2,
                              style: TextStyles.label.copyWith(
                                  color: AppColors.darkTextPrimary,
                                  fontSize: 11)),
                        ))
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ]),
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
