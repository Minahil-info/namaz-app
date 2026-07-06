import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:device_calendar/device_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../data/models/tasbeeh_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// ADD TASBEEH SCREEN
// Features:
//   • Pre-built Islamic tasbeeh options (SubhanAllah, Alhamdulillah etc.)
//   • Custom name + target
//   • Color picker (8 gold-themed colors)
//   • Daily reminder time
//   • Google/Apple Calendar event add via add_2_calendar
//   • Hive auto-save
// ─────────────────────────────────────────────────────────────────────────────

class _C {
  static const bg = Color(0xFF080808);
  static const bgCard = Color(0xFF111111);
  static const bgCardUp = Color(0xFF1A1A1A);
  static const gold = Color(0xFFD4A843);
  static const goldLt = Color(0xFFECC96A);
  static const goldDk = Color(0xFFA07C28);
  static const textPr = Color(0xFFF5F0E8);
  static const textSec = Color(0xFFAA9E88);
  static const textMut = Color(0xFF5A5048);
  static const border = Color(0xFF242424);
  static const bdrGold = Color(0xFF3A2E18);
}

// ── Pre-built options ─────────────────────────────────────────────────────────
class _PresetOpt {
  final String name, arabic, transliteration;
  final int target, color;
  final String time; // suggested time of day
  const _PresetOpt({
    required this.name,
    required this.arabic,
    required this.transliteration,
    required this.target,
    required this.color,
    required this.time,
  });
}

const _presets = [
  _PresetOpt(
      name: 'SubhanAllah',
      arabic: 'سُبْحَانَ اللَّه',
      transliteration: 'Glory be to Allah',
      target: 33,
      color: 0xFF5580A8,
      time: 'After Fajr'),
  _PresetOpt(
      name: 'Alhamdulillah',
      arabic: 'الْحَمْدُ لِلَّه',
      transliteration: 'Praise be to Allah',
      target: 33,
      color: 0xFF4A9070,
      time: 'After Dhuhr'),
  _PresetOpt(
      name: 'Allahu Akbar',
      arabic: 'اللَّهُ أَكْبَر',
      transliteration: 'Allah is the Greatest',
      target: 34,
      color: 0xFFCC6040,
      time: 'After Asr'),
  _PresetOpt(
      name: 'La ilaha illallah',
      arabic: 'لَا إِلَهَ إِلَّا اللَّه',
      transliteration: 'There is no god but Allah',
      target: 100,
      color: 0xFFD4A843,
      time: 'After Maghrib'),
  _PresetOpt(
      name: 'Astaghfirullah',
      arabic: 'أَسْتَغْفِرُ اللَّه',
      transliteration: 'I seek forgiveness of Allah',
      target: 100,
      color: 0xFF7060A8,
      time: 'After Isha'),
  _PresetOpt(
      name: 'Salawat',
      arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّد',
      transliteration: 'Durood on Prophet ﷺ',
      target: 100,
      color: 0xFFA07C28,
      time: 'Anytime'),
  _PresetOpt(
      name: 'Hasbunallah',
      arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيل',
      transliteration: 'Allah is enough for us',
      target: 40,
      color: 0xFF4A9070,
      time: 'Morning'),
  _PresetOpt(
      name: 'SubhanAllah Wabihamdihi',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      transliteration: 'Glory and praise be to Allah',
      target: 100,
      color: 0xFF5580A8,
      time: 'Evening'),
];

// ─────────────────────────────────────────────────────────────────────────────
class AddTasbeehScreen extends StatefulWidget {
  const AddTasbeehScreen({super.key});
  @override
  State<AddTasbeehScreen> createState() => _AddTasbeehScreenState();
}

class _AddTasbeehScreenState extends State<AddTasbeehScreen>
    with SingleTickerProviderStateMixin {
  // ── Mode ──────────────────────────────────────────────────────────────────
  bool _usePreset = true;
  int _selectedPreset = 0;

  // ── Custom fields ─────────────────────────────────────────────────────────
  final _nameCtrl = TextEditingController();
  final _arabicCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  int _selectedColor = 0xFFD4A843;

  // ── Calendar ──────────────────────────────────────────────────────────────
  bool _addToCalendar = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 6, minute: 0);
  String _selectedFreq = 'Daily';

  final _freqs = [
    'Daily',
    'After Fajr',
    'After Dhuhr',
    'After Asr',
    'After Maghrib',
    'After Isha',
    'Custom'
  ];

  // ── Animation ─────────────────────────────────────────────────────────────
  late final AnimationController _entryCtrl;

  final _colors = [
    0xFFD4A843, // Gold
    0xFF5580A8, // Fajr blue
    0xFF4A9070, // Asr green
    0xFFCC6040, // Maghrib orange
    0xFF7060A8, // Isha purple
    0xFFA07C28, // Dark gold
    0xFF608060, // Forest green
    0xFF804060, // Rose
  ];

  @override
  void initState() {
    super.initState();
    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..forward();
  }

  @override
  void dispose() {
    _entryCtrl.dispose();
    _nameCtrl.dispose();
    _arabicCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  // ── Save ──────────────────────────────────────────────────────────────────
  Future<void> _save() async {
    String name, arabic;
    int target, colorVal;

    if (_usePreset) {
      final p = _presets[_selectedPreset];
      name = p.name;
      arabic = p.arabic;
      target = p.target;
      colorVal = p.color;
    } else {
      name = _nameCtrl.text.trim();
      arabic = _arabicCtrl.text.trim();
      if (name.isEmpty) {
        _toast('Please enter a name');
        return;
      }
      target = int.tryParse(_targetCtrl.text.trim()) ?? 33;
      colorVal = _selectedColor;
    }

    final t = Tasbeeh(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      arabicText: arabic,
      targetCount: target,
      startDate: DateTime.now(),
      durationType: _selectedFreq,
      colorValue: colorVal,
      currentCount: 0,
      isCompleted: false,
    );

    try {
      final box = Hive.box<Tasbeeh>('tasbeehBox');
      await box.put(t.id, t);

      // Calendar add
      if (_addToCalendar) await _addCalendarEvent(name, arabic);

      if (mounted) {
        HapticFeedback.mediumImpact();
        Navigator.pop(context);
        // Show gold snackbar
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Text('📿', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Text('$name added! Bismillah 🤲',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Poppins')),
          ]),
          backgroundColor: const Color(0xFF1A1200),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: _C.gold.withOpacity(.5))),
          margin: const EdgeInsets.all(16),
        ));
      }
    } catch (e) {
      debugPrint('[AddTasbeeh] save error: $e');
      _toast('Error saving. Please try again.');
    }
  }

  final DeviceCalendarPlugin _deviceCalendarPlugin = DeviceCalendarPlugin();

  Future<void> _addCalendarEvent(String name, String arabic) async {
    try {
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();

      if (permissionsGranted.data == false) {
        await _deviceCalendarPlugin.requestPermissions();
      }

      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();

      final calendars = calendarsResult.data;
      if (calendars == null || calendars.isEmpty) return;

      final calendarId = calendars.first.id;

      final now = DateTime.now();

      final startDate = tz.TZDateTime.local(
        now.year,
        now.month,
        now.day,
        _reminderTime.hour,
        _reminderTime.minute,
      );

      final endDate = startDate.add(const Duration(minutes: 15));

      final event = Event(
        calendarId!,
        title: '📿 $name - Tasbeeh',
        description: 'Daily Tasbeeh: $arabic\n\nApp: DeenConnect',
        start: startDate,
        end: endDate,
      );

      await _deviceCalendarPlugin.createOrUpdateEvent(event);

      debugPrint("Tasbeeh event added ✅");
    } catch (e) {
      debugPrint("Calendar error: $e");
    }
  }

  void _toast(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: const Color(0xFF333333),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
                primary: _C.gold, surface: Color(0xFF111111)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(children: [
          // ── Header ──────────────────────────────────────────────────────
          _buildHeader(),
          // ── Body ────────────────────────────────────────────────────────
          Expanded(
              child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // ── Mode toggle ────────────────────────────────────────────
              _buildModeToggle(),
              const SizedBox(height: 20),

              // ── Content based on mode ──────────────────────────────────
              if (_usePreset) _buildPresetSection() else _buildCustomSection(),

              const SizedBox(height: 20),

              // ── Schedule section ───────────────────────────────────────
              _buildScheduleSection(),
              const SizedBox(height: 28),

              // ── Save button ────────────────────────────────────────────
              _buildSaveButton(),
            ]),
          )),
        ]),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(.06),
                  border: Border.all(color: Colors.white.withOpacity(.1))),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: _C.textSec, size: 15)),
        ),
        const SizedBox(width: 14),
        const Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('New Tasbeeh',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins')),
          Text('Daily dhikr schedule karo',
              style: TextStyle(
                  color: _C.textMut, fontSize: 11, fontFamily: 'Poppins')),
        ])),
        const Text('📿', style: TextStyle(fontSize: 28)),
      ]),
    );
  }

  // ── Mode toggle ───────────────────────────────────────────────────────────
  Widget _buildModeToggle() {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: _C.bgCard,
          border: Border.all(color: _C.border)),
      child: Row(children: [
        _toggleTab('Preset Options', _usePreset,
            () => setState(() => _usePreset = true)),
        _toggleTab(
            'Custom', !_usePreset, () => setState(() => _usePreset = false)),
      ]),
    );
  }

  Widget _toggleTab(String lbl, bool active, VoidCallback fn) => Expanded(
        child: GestureDetector(
          onTap: fn,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: active
                    ? const LinearGradient(colors: [_C.goldDk, _C.gold])
                    : null),
            child: Center(
                child: Text(lbl,
                    style: TextStyle(
                        color: active ? const Color(0xFF080808) : _C.textMut,
                        fontSize: 12,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                        fontFamily: 'Poppins'))),
          ),
        ),
      );

  // ── Preset section ────────────────────────────────────────────────────────
  Widget _buildPresetSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionLabel('Choose Tasbeeh'),
      const SizedBox(height: 12),
      ...List.generate(_presets.length, (i) {
        final p = _presets[i];
        final color = Color(p.color);
        final active = _selectedPreset == i;

        return GestureDetector(
          onTap: () => setState(() => _selectedPreset = i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: active
                  ? LinearGradient(
                      begin: const Alignment(-1, -.5),
                      end: const Alignment(1, .5),
                      colors: [
                          color.withOpacity(.22),
                          _C.bgCard,
                          color.withOpacity(.06)
                        ])
                  : null,
              color: active ? null : _C.bgCard,
              border: Border.all(
                  color: active ? color.withOpacity(.6) : _C.border,
                  width: active ? 1.5 : 1),
              boxShadow: active
                  ? [
                      BoxShadow(
                          color: color.withOpacity(.2),
                          blurRadius: 20,
                          offset: const Offset(0, 5)),
                      const BoxShadow(color: Colors.black, blurRadius: 8),
                    ]
                  : [const BoxShadow(color: Colors.black, blurRadius: 5)],
            ),
            child: Row(children: [
              // Color dot
              Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                          begin: const Alignment(-.7, -.9),
                          end: const Alignment(.7, .9),
                          colors: [
                            color.withOpacity(.35),
                            color.withOpacity(.1)
                          ]),
                      border: Border.all(color: color.withOpacity(.5))),
                  child: Center(
                      child: Text('📿',
                          style: TextStyle(fontSize: active ? 20 : 16)))),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Text(p.name,
                          style: TextStyle(
                              color: active ? Colors.white : _C.textPr,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins')),
                      const SizedBox(width: 8),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              color: color.withOpacity(.12),
                              border: Border.all(color: color.withOpacity(.3))),
                          child: Text(p.time,
                              style: TextStyle(
                                  color: color,
                                  fontSize: 8,
                                  letterSpacing: .5,
                                  fontFamily: 'Poppins'))),
                    ]),
                    const SizedBox(height: 3),
                    Text(p.arabic,
                        style: const TextStyle(
                            fontFamily: 'Amiri',
                            fontSize: 16,
                            color: _C.textSec,
                            height: 1.4)),
                    Text(p.transliteration,
                        style: const TextStyle(
                            color: _C.textMut,
                            fontSize: 10,
                            fontFamily: 'Poppins')),
                  ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('×${p.target}',
                    style: TextStyle(
                        color: active ? color : _C.textMut,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins')),
                const Text('target',
                    style: TextStyle(
                        color: _C.textMut, fontSize: 9, fontFamily: 'Poppins')),
              ]),
            ]),
          ),
        );
      }),
    ]);
  }

  // ── Custom section ────────────────────────────────────────────────────────
  Widget _buildCustomSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _sectionLabel('Custom Tasbeeh'),
      const SizedBox(height: 14),
      _goldField('Tasbeeh Name', 'e.g. SubhanAllah', _nameCtrl),
      const SizedBox(height: 12),
      _goldField('Arabic Text (optional)', 'سُبْحَانَ اللَّه', _arabicCtrl,
          style: const TextStyle(
              fontFamily: 'Amiri', fontSize: 18, color: _C.gold, height: 1.6)),
      const SizedBox(height: 12),
      _goldField('Target Count', 'e.g. 33, 99, 100', _targetCtrl,
          inputType: TextInputType.number),
      const SizedBox(height: 18),
      _sectionLabel('Choose Color'),
      const SizedBox(height: 12),
      SizedBox(
        height: 50,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _colors.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (_, i) {
            final c = Color(_colors[i]);
            final active = _selectedColor == _colors[i];
            return GestureDetector(
              onTap: () => setState(() => _selectedColor = _colors[i]),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c,
                    border: Border.all(
                        color: active ? Colors.white : Colors.transparent,
                        width: 2.5),
                    boxShadow: active
                        ? [BoxShadow(color: c.withOpacity(.5), blurRadius: 14)]
                        : []),
                child: active
                    ? const Icon(Icons.check_rounded,
                        color: Colors.white, size: 20)
                    : null,
              ),
            );
          },
        ),
      ),
    ]);
  }

  // ── Schedule section ──────────────────────────────────────────────────────
  Widget _buildScheduleSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: _C.bgCard,
          border: Border.all(color: _C.bdrGold)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _C.gold.withOpacity(.1),
                  border: Border.all(color: _C.gold.withOpacity(.3))),
              child: const Center(
                  child: Text('📅', style: TextStyle(fontSize: 14)))),
          const SizedBox(width: 10),
          const Text('Schedule & Reminder',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins')),
        ]),
        const SizedBox(height: 16),

        // Frequency
        _sectionLabel('Frequency'),
        const SizedBox(height: 10),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _freqs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final active = _selectedFreq == _freqs[i];
              return GestureDetector(
                onTap: () => setState(() => _selectedFreq = _freqs[i]),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      gradient: active
                          ? const LinearGradient(colors: [_C.goldDk, _C.gold])
                          : null,
                      color: active ? null : _C.bgCardUp,
                      border: Border.all(color: active ? _C.gold : _C.border)),
                  child: Text(_freqs[i],
                      style: TextStyle(
                          color: active ? const Color(0xFF080808) : _C.textSec,
                          fontSize: 11,
                          fontWeight:
                              active ? FontWeight.w800 : FontWeight.w500,
                          fontFamily: 'Poppins')),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // Reminder time
        GestureDetector(
          onTap: _pickTime,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: _C.bgCardUp,
                border: Border.all(color: _C.border)),
            child: Row(children: [
              const Icon(Icons.access_time_rounded, color: _C.gold, size: 20),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    const Text('Reminder Time',
                        style: TextStyle(
                            color: _C.textSec,
                            fontSize: 11,
                            fontFamily: 'Poppins')),
                    Text(_reminderTime.format(context),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Poppins')),
                  ])),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: _C.gold.withOpacity(.1),
                    border: Border.all(color: _C.gold.withOpacity(.3))),
                child: const Text('Change',
                    style: TextStyle(
                        color: _C.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins')),
              ),
            ]),
          ),
        ),

        const SizedBox(height: 14),

        // Google Calendar toggle
        GestureDetector(
          onTap: () => setState(() => _addToCalendar = !_addToCalendar),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: _addToCalendar ? _C.gold.withOpacity(.07) : _C.bgCardUp,
                border: Border.all(
                    color:
                        _addToCalendar ? _C.gold.withOpacity(.4) : _C.border)),
            child: Row(children: [
              Image.asset('assets/images/google_calendar.png',
                  width: 24,
                  height: 24,
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.calendar_month_rounded,
                      color: _C.gold,
                      size: 22)),
              const SizedBox(width: 12),
              const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Add to Google Calendar',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins')),
                    Text('Daily reminder event add hoga',
                        style: TextStyle(
                            color: _C.textMut,
                            fontSize: 10,
                            fontFamily: 'Poppins')),
                  ])),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 44,
                height: 24,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: _addToCalendar ? _C.gold : _C.border),
                child: AnimatedAlign(
                  duration: const Duration(milliseconds: 220),
                  alignment: _addToCalendar
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                      width: 20,
                      height: 20,
                      decoration: const BoxDecoration(
                          shape: BoxShape.circle, color: Colors.white)),
                ),
              ),
            ]),
          ),
        ),
      ]),
    );
  }

  // ── Save button ───────────────────────────────────────────────────────────
  Widget _buildSaveButton() {
    final activeColor = _usePreset
        ? Color(_presets[_selectedPreset].color)
        : Color(_selectedColor);
    return GestureDetector(
      onTap: _save,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient:
                const LinearGradient(colors: [_C.goldDk, _C.gold, _C.goldLt]),
            boxShadow: [
              BoxShadow(
                  color: _C.gold.withOpacity(.35),
                  blurRadius: 24,
                  offset: const Offset(0, 8)),
              const BoxShadow(color: Colors.black, blurRadius: 12),
            ]),
        child:
            const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text('📿', style: TextStyle(fontSize: 20)),
          SizedBox(width: 10),
          Text('Start Tasbeeh — Bismillah',
              style: TextStyle(
                  color: Color(0xFF080808),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins')),
        ]),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _sectionLabel(String text) => Row(children: [
        Container(
            width: 3,
            height: 14,
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_C.goldLt, _C.gold]),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFamily: 'Poppins')),
      ]);

  Widget _goldField(String label, String hint, TextEditingController ctrl,
      {TextInputType? inputType, TextStyle? style}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label,
          style: const TextStyle(
              color: _C.textSec,
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins')),
      const SizedBox(height: 6),
      Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: _C.bgCard,
            border: Border.all(color: _C.border)),
        child: TextField(
          controller: ctrl,
          keyboardType: inputType,
          style: style ??
              const TextStyle(
                  color: Colors.white, fontFamily: 'Poppins', fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(color: _C.textMut, fontFamily: 'Poppins'),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ),
    ]);
  }
}
