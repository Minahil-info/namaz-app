import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';

import 'package:deen_connect/data/models/tasbeeh_model.dart';

// ─────────────────────────────────────────────────────────────────────────────
// COLOR TOKENS — Obsidian Gold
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
  static const success = Color(0xFF4A9070);
  static const danger = Color(0xFFCC6040);
}

// ─────────────────────────────────────────────────────────────────────────────
// TASBEEH COUNTER SCREEN
// Features:
//   • Real bead ring (33 beads) with 3D highlights
//   • Arc view toggle
//   • Hive auto-save every tap
//   • Streak system with midnight warning notification
//   • Daily tracker save
//   • Quick-add buttons (+1 +10 +33 +100)
//   • Multi-round support
// ─────────────────────────────────────────────────────────────────────────────
class TasbeehScreen extends StatefulWidget {
  final Tasbeeh tasbeeh;
  const TasbeehScreen({super.key, required this.tasbeeh});
  @override
  State<TasbeehScreen> createState() => _TasbeehScreenState();
}

class _TasbeehScreenState extends State<TasbeehScreen>
    with TickerProviderStateMixin {
  // ── Animations ────────────────────────────────────────────────────────────
  late final AnimationController _tapCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _completionCtrl;
  late final AnimationController _bgCtrl;

  late final Animation<double> _tapScale;
  late final Animation<double> _pulse;
  late final Animation<double> _completionScale;
  late final Animation<double> _bgRot;

  // ── State ─────────────────────────────────────────────────────────────────
  int _count = 0;
  int _streakDays = 0;
  int _totalRounds = 0;
  bool _isCompleted = false;
  bool _showBeads = true; // bead ring vs arc toggle
  DateTime? _lastDate;

  @override
  void initState() {
    super.initState();

    _count = widget.tasbeeh.currentCount;
    _isCompleted = _count >= widget.tasbeeh.targetCount;
    _totalRounds = widget.tasbeeh.targetCount > 0
        ? _count ~/ widget.tasbeeh.targetCount
        : 0;

    _tapCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 190));
    _tapScale = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.87), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.87, end: 1.0), weight: 60),
    ]).animate(CurvedAnimation(parent: _tapCtrl, curve: Curves.easeInOut));

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: .35, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _completionCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _completionScale = Tween<double>(begin: .4, end: 1.0).animate(
        CurvedAnimation(parent: _completionCtrl, curve: Curves.elasticOut));

    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 90))
          ..repeat();
    _bgRot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgCtrl);

    _loadStreak();
  }

  @override
  void dispose() {
    _tapCtrl.dispose();
    _pulseCtrl.dispose();
    _completionCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // CORE COUNTER LOGIC
  // ══════════════════════════════════════════════════════════════════════════
  void _increment() {
    if (_isCompleted) {
      // Completed already — offer new round via snackbar tap
      _offerNewRound();
      return;
    }
    HapticFeedback.lightImpact();
    _tapCtrl.forward(from: 0);

    setState(() {
      _count++;
      widget.tasbeeh.currentCount = _count;
      widget.tasbeeh.lastUpdated = DateTime.now();
    });
    widget.tasbeeh.save();
    _saveDailyProgress();

    if (_count >= widget.tasbeeh.targetCount) {
      setState(() => _isCompleted = true);
      _updateStreak();
      _completionCtrl.forward(from: 0);
      Future.delayed(const Duration(milliseconds: 280), _showCompletionDialog);
    }
  }

  void _quickAdd(int n) {
    if (_isCompleted) return;
    HapticFeedback.mediumImpact();
    final newCount = math.min(_count + n, widget.tasbeeh.targetCount);
    setState(() {
      _count = newCount;
      widget.tasbeeh.currentCount = _count;
      widget.tasbeeh.lastUpdated = DateTime.now();
    });
    widget.tasbeeh.save();
    _saveDailyProgress();
    if (_count >= widget.tasbeeh.targetCount && !_isCompleted) {
      setState(() => _isCompleted = true);
      _updateStreak();
      Future.delayed(const Duration(milliseconds: 200), _showCompletionDialog);
    }
  }

  void _newRound() {
    setState(() {
      _totalRounds++;
      _count = 0;
      _isCompleted = false;
      widget.tasbeeh.currentCount = 0;
      widget.tasbeeh.lastUpdated = DateTime.now();
    });
    widget.tasbeeh.save();
    HapticFeedback.heavyImpact();
  }

  void _resetCounter() {
    _showConfirmDialog(
      title: 'Reset Counter',
      body: 'Counter zero ho jaega.\nStreak safe rahega.',
      okLabel: 'Reset',
      okColor: _C.danger,
      onOk: () {
        setState(() {
          _count = 0;
          _isCompleted = false;
          widget.tasbeeh.currentCount = 0;
        });
        widget.tasbeeh.save();
        Navigator.pop(context);
      },
    );
  }

  void _offerNewRound() {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        const Text('✨', style: TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        const Expanded(
            child: Text('Tasbeeh mukammal! New round start karein?',
                style: TextStyle(
                    fontWeight: FontWeight.w600, color: Colors.white))),
        GestureDetector(
          onTap: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            _newRound();
          },
          child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_C.goldDk, _C.gold]),
                  borderRadius: BorderRadius.circular(8)),
              child: const Text('New Round',
                  style: TextStyle(
                      color: Color(0xFF080808),
                      fontWeight: FontWeight.w800,
                      fontSize: 12))),
        ),
      ]),
      backgroundColor: _C.bgCardUp,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 5),
    ));
  }

  // ══════════════════════════════════════════════════════════════════════════
  // HIVE — Streak + Daily Tracker
  // ══════════════════════════════════════════════════════════════════════════
  Future<void> _loadStreak() async {
    try {
      final box = await Hive.openBox('tasbeeh_preferences');
      _streakDays =
          box.get('${widget.tasbeeh.id}_streak', defaultValue: 0) as int;
      _lastDate = box.get('${widget.tasbeeh.id}_last_date') as DateTime?;

      if (_lastDate != null) {
        final diff = _daysBetween(_lastDate!, DateTime.now());
        if (diff > 1) {
          // Streak broken
          _streakDays = 0;
          await box.put('${widget.tasbeeh.id}_streak', 0);
        }
      }
      if (mounted) setState(() {});
      // Check streak warning after loading
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _checkStreakWarning());
    } catch (e) {
      debugPrint('[Tasbeeh] loadStreak: $e');
    }
  }

  Future<void> _updateStreak() async {
    try {
      final today = DateTime.now();
      final box = await Hive.openBox('tasbeeh_preferences');
      final last = box.get('${widget.tasbeeh.id}_last_date') as DateTime?;

      if (last == null) {
        _streakDays = 1;
      } else {
        final diff = _daysBetween(last, today);
        if (diff == 1) {
          _streakDays++;
        } else if (diff > 1) {
          _streakDays = 1;
        }
        // diff == 0 → same day, no change
      }

      await box.put('${widget.tasbeeh.id}_streak', _streakDays);
      await box.put('${widget.tasbeeh.id}_last_date', today);
      widget.tasbeeh.streakDays = _streakDays;
      widget.tasbeeh.save();
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('[Tasbeeh] updateStreak: $e');
    }
  }

  Future<void> _saveDailyProgress() async {
    try {
      final box = await Hive.openBox('tasbeeh_preferences');
      final d = DateTime.now();
      final key = 'daily_progress_${d.year}-${d.month}-${d.day}';
      final cur = box.get(key, defaultValue: 0) as int;
      await box.put(key, cur + 1);
    } catch (_) {}
  }

  void _checkStreakWarning() {
    if (_streakDays < 1 || !mounted || _isCompleted) return;
    final hour = DateTime.now().hour;
    if (hour >= 20) {
      final midnight = DateTime(
          DateTime.now().year, DateTime.now().month, DateTime.now().day + 1);
      final hrs = midnight.difference(DateTime.now()).inHours;
      final mins = midnight.difference(DateTime.now()).inMinutes % 60;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          const Text('🔥', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
              child: Text(
                  'Your $_streakDays-day streak will end in ${hrs}h ${mins}m!\nComplete today\'s tasbeeh to keep it.',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      height: 1.4))),
        ]),
        backgroundColor: _C.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 7),
      ));
    }
  }

  int _daysBetween(DateTime a, DateTime b) {
    final da = DateTime(a.year, a.month, a.day);
    final db = DateTime(b.year, b.month, b.day);
    return db.difference(da).inDays;
  }

  // ══════════════════════════════════════════════════════════════════════════
  // DIALOGS
  // ══════════════════════════════════════════════════════════════════════════
  void _showCompletionDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(.8),
      builder: (_) => ScaleTransition(
        scale: _completionScale,
        child: Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment(-1, -1),
                    end: Alignment(1, 1),
                    colors: [
                      Color(0xFF1C1608),
                      Color(0xFF111111),
                      Color(0xFF252010)
                    ]),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: _C.gold.withOpacity(.5), width: 1.5),
                boxShadow: [
                  BoxShadow(color: _C.gold.withOpacity(.3), blurRadius: 40)
                ]),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              // Gold star burst
              Stack(alignment: Alignment.center, children: [
                Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [
                          _C.gold.withOpacity(.3),
                          Colors.transparent
                        ]))),
                Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                            colors: [Color(0xFF252010), Color(0xFF1A1200)]),
                        border: Border.all(color: _C.gold, width: 2)),
                    child: const Center(
                        child: Text('✨', style: TextStyle(fontSize: 32)))),
              ]),
              const SizedBox(height: 16),
              const Text('الحمد لله',
                  style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 28,
                      color: _C.goldLt,
                      height: 1.6)),
              const SizedBox(height: 8),
              const Text('Mubarak Ho! 🎉',
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFamily: 'Poppins')),
              const SizedBox(height: 6),
              Text('${widget.tasbeeh.name} mukammal!',
                  style: const TextStyle(
                      color: _C.textSec, fontSize: 13, fontFamily: 'Poppins'),
                  textAlign: TextAlign.center),
              const SizedBox(height: 14),
              // Streak row
              if (_streakDays > 0)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: _C.success.withOpacity(.1),
                      border: Border.all(color: _C.success.withOpacity(.35))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Text('🔥', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 8),
                    Text('$_streakDays day streak!',
                        style: const TextStyle(
                            color: _C.success,
                            fontWeight: FontWeight.w800,
                            fontSize: 14)),
                  ]),
                ),
              const SizedBox(height: 22),
              Row(children: [
                Expanded(
                    child: _outlineBtn('Close', () => Navigator.pop(context))),
                const SizedBox(width: 12),
                Expanded(
                    child: _goldBtn('New Round', () {
                  Navigator.pop(context);
                  _newRound();
                })),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  void _showConfirmDialog({
    required String title,
    required String body,
    required String okLabel,
    required Color okColor,
    required VoidCallback onOk,
  }) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: _C.bgCard,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _C.border)),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins')),
                const SizedBox(height: 10),
                Text(body,
                    style: const TextStyle(
                        color: _C.textSec,
                        fontSize: 13,
                        height: 1.6,
                        fontFamily: 'Poppins')),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                      child:
                          _outlineBtn('Cancel', () => Navigator.pop(context))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: GestureDetector(
                    onTap: onOk,
                    child: Container(
                        height: 46,
                        decoration: BoxDecoration(
                            color: okColor.withOpacity(.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: okColor.withOpacity(.5))),
                        child: Center(
                            child: Text(okLabel,
                                style: TextStyle(
                                    color: okColor,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Poppins')))),
                  )),
                ]),
              ]),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    final color = Color(widget.tasbeeh.colorValue);
    final target = widget.tasbeeh.targetCount;
    final pct = target > 0 ? (_count / target).clamp(.0, 1.0) : .0;

    return Scaffold(
      backgroundColor: _C.bg,
      body: GestureDetector(
        onTap: _increment,
        behavior: HitTestBehavior.opaque,
        child: Stack(children: [
          // Rotating geo bg
          AnimatedBuilder(
              animation: _bgRot,
              builder: (_, __) => CustomPaint(
                  painter: _BgPainter(rot: _bgRot.value, color: color),
                  size: MediaQuery.of(context).size)),
          // Color ambient top
          AnimatedBuilder(
              animation: _pulse,
              builder: (_, __) => Container(
                      decoration: BoxDecoration(
                          gradient: RadialGradient(
                              center: Alignment.topCenter,
                              radius: .8,
                              colors: [
                        color.withOpacity(.08 * _pulse.value),
                        Colors.transparent
                      ])))),

          SafeArea(
              child: Column(children: [
            // ── AppBar ────────────────────────────────────────────────────
            _buildAppBar(color),
            const SizedBox(height: 4),
            // ── Stats strip ───────────────────────────────────────────────
            _buildStatsStrip(color, pct),
            const SizedBox(height: 8),
            // ── Counter area — fills remaining space ──────────────────────
            Expanded(
                child: Center(
              child: AnimatedBuilder(
                animation: Listenable.merge([_tapCtrl, _pulseCtrl]),
                builder: (_, __) => ScaleTransition(
                  scale: _tapScale,
                  child: _showBeads
                      ? _buildBeadCounter(color, pct)
                      : _buildArcCounter(color, pct),
                ),
              ),
            )),
            // ── Arabic card ───────────────────────────────────────────────
            _buildArabicCard(color),
            const SizedBox(height: 14),
            // ── Quick add row ─────────────────────────────────────────────
            _buildQuickRow(color),
            SizedBox(height: MediaQuery.of(context).padding.bottom + 14),
          ])),
        ]),
      ),
    );
  }

  // ── AppBar row ────────────────────────────────────────────────────────────
  Widget _buildAppBar(Color color) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(children: [
        _iconBtn(
            Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
        const SizedBox(width: 12),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.tasbeeh.name,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  fontFamily: 'Poppins')),
          Text(widget.tasbeeh.arabicText,
              style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 14,
                  height: 1.4,
                  color: color.withOpacity(.75))),
        ])),
        if (_streakDays > 0) _streakBadge(),
        const SizedBox(width: 8),
        // View toggle
        GestureDetector(
          onTap: () => setState(() => _showBeads = !_showBeads),
          child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(.1),
                  border: Border.all(color: color.withOpacity(.3))),
              child: Icon(
                  _showBeads
                      ? Icons.donut_large_rounded
                      : Icons.blur_circular_rounded,
                  color: color,
                  size: 17)),
        ),
        const SizedBox(width: 8),
        _iconBtn(Icons.refresh_rounded, _resetCounter),
      ]),
    );
  }

  Widget _buildStatsStrip(Color color, double pct) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        _statChip('Round', '${_totalRounds + 1}', color),
        const SizedBox(width: 8),
        _statChip('Done', '${(pct * 100).toInt()}%', color),
        const SizedBox(width: 8),
        _statChip('Target', '${widget.tasbeeh.targetCount}', color),
        if (_isCompleted) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: _C.success.withOpacity(.1),
                border: Border.all(color: _C.success.withOpacity(.3))),
            child: GestureDetector(
              onTap: _newRound,
              child: const Text('+ New Round',
                  style: TextStyle(
                      color: _C.success,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Poppins')),
            ),
          ),
        ],
      ]),
    );
  }

  // ── BEAD RING — 33 beads like a real tasbeeh ─────────────────────────────
  Widget _buildBeadCounter(Color color, double pct) {
    const totalBeads = 33;
    final filledBeads = (pct * totalBeads).round().clamp(0, totalBeads);

    return SizedBox(
      width: 290,
      height: 290,
      child: Stack(alignment: Alignment.center, children: [
        // Outer ambient glow
        AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      color.withOpacity(.12 * _pulse.value),
                      Colors.transparent
                    ])))),
        // Bead ring painted
        CustomPaint(
            painter: _BeadRingPainter(
                color: color,
                totalBeads: totalBeads,
                filledBeads: filledBeads,
                pulse: _pulse.value),
            size: const Size(290, 290)),
        // Center tap button
        _buildCenterBtn(color, pct),
      ]),
    );
  }

  // ── ARC VIEW ─────────────────────────────────────────────────────────────
  Widget _buildArcCounter(Color color, double pct) {
    return SizedBox(
      width: 290,
      height: 290,
      child: Stack(alignment: Alignment.center, children: [
        AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
                width: 290,
                height: 290,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [
                      color.withOpacity(.12 * _pulse.value),
                      Colors.transparent
                    ])))),
        AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => CustomPaint(
                painter:
                    _ArcPainter(color: color, pct: pct, pulse: _pulse.value),
                size: const Size(290, 290))),
        _buildCenterBtn(color, pct),
      ]),
    );
  }

  Widget _buildCenterBtn(Color color, double pct) {
    return Container(
      width: 178,
      height: 178,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
            begin: const Alignment(-.7, -.9),
            end: const Alignment(.7, .9),
            colors: [
              color.withOpacity(.38),
              color.withOpacity(.15),
              color.withOpacity(.06)
            ]),
        border: Border.all(color: color.withOpacity(.55), width: 2),
        boxShadow: [
          BoxShadow(
              color: color.withOpacity(.38), blurRadius: 35, spreadRadius: 2),
          const BoxShadow(color: Colors.black, blurRadius: 22),
        ],
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Text('$_count',
                style: TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    fontFamily: 'Poppins',
                    shadows: [
                      Shadow(
                          color: color.withOpacity(.65 * _pulse.value),
                          blurRadius: 22)
                    ]))),
        Text('/ ${widget.tasbeeh.targetCount}',
            style: const TextStyle(
                color: Colors.white54, fontSize: 15, fontFamily: 'Poppins')),
        const SizedBox(height: 4),
        Text('${(pct * 100).toInt()}%',
            style: TextStyle(
                color: color.withOpacity(.9),
                fontSize: 11,
                letterSpacing: 2,
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(_isCompleted ? 'TAP = NEW' : 'TAP',
            style: const TextStyle(
                color: Colors.white38,
                fontSize: 9,
                letterSpacing: 2,
                fontFamily: 'Poppins')),
      ]),
    );
  }

  Widget _buildArabicCard(Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            color: _C.bgCard,
            border: Border.all(color: color.withOpacity(.3))),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(widget.tasbeeh.arabicText,
              style: TextStyle(
                  fontFamily: 'Amiri',
                  fontSize: 26,
                  color: color,
                  height: 1.8)),
        ]),
      ),
    );
  }

  Widget _buildQuickRow(Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(children: [
        _qBtn('+1', color, () => _quickAdd(1)),
        const SizedBox(width: 8),
        _qBtn('+10', color, () => _quickAdd(10)),
        const SizedBox(width: 8),
        _qBtn('+33', color, () => _quickAdd(33)),
        const SizedBox(width: 8),
        _qBtn('+100', color, () => _quickAdd(100)),
      ]),
    );
  }

  // ── Small helpers ─────────────────────────────────────────────────────────
  Widget _goldBtn(String lbl, VoidCallback fn) => GestureDetector(
      onTap: fn,
      child: Container(
          height: 46,
          decoration: BoxDecoration(
              gradient:
                  const LinearGradient(colors: [_C.goldDk, _C.gold, _C.goldLt]),
              borderRadius: BorderRadius.circular(12)),
          child: Center(
              child: Text(lbl,
                  style: const TextStyle(
                      color: Color(0xFF080808),
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins')))));

  Widget _outlineBtn(String lbl, VoidCallback fn) => GestureDetector(
      onTap: fn,
      child: Container(
          height: 46,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _C.border)),
          child: Center(
              child: Text(lbl,
                  style: const TextStyle(
                      color: _C.textSec,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')))));

  Widget _qBtn(String lbl, Color c, VoidCallback fn) => Expanded(
        child: GestureDetector(
          onTap: fn,
          child: Container(
              height: 50,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                      begin: const Alignment(-.5, -1),
                      end: const Alignment(.5, 1),
                      colors: [c.withOpacity(.25), c.withOpacity(.07)]),
                  border: Border.all(color: c.withOpacity(.4))),
              child: Center(
                  child: Text(lbl,
                      style: TextStyle(
                          color: c,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                          fontFamily: 'Poppins')))),
        ),
      );

  Widget _statChip(String lbl, String val, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: c.withOpacity(.08),
            border: Border.all(color: c.withOpacity(.2))),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(val,
              style: TextStyle(
                  color: c,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins')),
          Text(lbl,
              style: const TextStyle(
                  color: _C.textMut,
                  fontSize: 9,
                  letterSpacing: .5,
                  fontFamily: 'Poppins')),
        ]),
      );

  Widget _iconBtn(IconData icon, VoidCallback fn) => GestureDetector(
      onTap: fn,
      child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(.06),
              border: Border.all(color: Colors.white.withOpacity(.1))),
          child: Icon(icon, color: _C.textSec, size: 16)));

  Widget _streakBadge() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: const Color(0xFFFF6B35).withOpacity(.14),
            border: Border.all(color: const Color(0xFFFF6B35).withOpacity(.4))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('🔥', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text('$_streakDays',
              style: const TextStyle(
                  color: Color(0xFFFFAA6B),
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  fontFamily: 'Poppins')),
        ]),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// BEAD RING PAINTER — 33 beads with 3D highlight + glow
// ─────────────────────────────────────────────────────────────────────────────
class _BeadRingPainter extends CustomPainter {
  final Color color;
  final int totalBeads, filledBeads;
  final double pulse;
  const _BeadRingPainter(
      {required this.color,
      required this.totalBeads,
      required this.filledBeads,
      required this.pulse});

  @override
  void paint(Canvas canvas, Size sz) {
    final cx = sz.width / 2, cy = sz.height / 2;
    final ring = sz.width * .44;

    // Thread
    canvas.drawCircle(
        Offset(cx, cy),
        ring,
        Paint()
          ..color = color.withOpacity(.12)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4);

    for (int i = 0; i < totalBeads; i++) {
      final angle = (i / totalBeads) * 2 * math.pi - math.pi / 2;
      final bx = cx + ring * math.cos(angle);
      final by = cy + ring * math.sin(angle);
      final filled = i < filledBeads;
      final isHead = i == 0; // head bead: larger
      final r = isHead ? 13.0 : (filled ? 10.0 : 7.8);

      // Shadow
      canvas.drawCircle(
          Offset(bx + 2, by + 3),
          r,
          Paint()
            ..color = Colors.black.withOpacity(.25)
            ..style = PaintingStyle.fill);

      // Fill
      final fp = Paint()..style = PaintingStyle.fill;
      if (filled) {
        fp.shader = RadialGradient(
          center: const Alignment(-.35, -.4),
          colors: [color.withOpacity(.95), color.withOpacity(.55)],
        ).createShader(Rect.fromCircle(center: Offset(bx, by), radius: r));
      } else {
        fp.color = const Color(0xFF1A1A1A);
      }
      canvas.drawCircle(Offset(bx, by), r, fp);

      // Glow
      if (filled) {
        canvas.drawCircle(
            Offset(bx, by),
            r,
            Paint()
              ..color = color.withOpacity(.28 * pulse)
              ..style = PaintingStyle.fill
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7));
      }

      // Border
      canvas.drawCircle(
          Offset(bx, by),
          r,
          Paint()
            ..color = filled ? color.withOpacity(.7) : color.withOpacity(.14)
            ..style = PaintingStyle.stroke
            ..strokeWidth = filled ? 1.5 : .9);

      // Specular highlight
      canvas.drawCircle(
          Offset(bx - r * .28, by - r * .34),
          r * .22,
          Paint()
            ..color = Colors.white.withOpacity(filled ? .42 : .1)
            ..style = PaintingStyle.fill);
    }
  }

  @override
  bool shouldRepaint(_BeadRingPainter o) =>
      o.filledBeads != filledBeads || o.pulse != pulse;
}

// ─────────────────────────────────────────────────────────────────────────────
// ARC PAINTER
// ─────────────────────────────────────────────────────────────────────────────
class _ArcPainter extends CustomPainter {
  final Color color;
  final double pct, pulse;
  const _ArcPainter(
      {required this.color, required this.pct, required this.pulse});

  @override
  void paint(Canvas canvas, Size sz) {
    final cx = sz.width / 2, cy = sz.height / 2;
    final r = sz.width * .46;
    const s = -math.pi / 2;

    canvas.drawCircle(
        Offset(cx, cy),
        r,
        Paint()
          ..color = const Color(0xFF222222)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round);

    if (pct > .005) {
      canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          s,
          2 * math.pi * pct,
          false,
          Paint()
            ..color = color.withOpacity(.28 * pulse)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 16
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));

      canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          s,
          2 * math.pi * pct,
          false,
          Paint()
            ..shader = SweepGradient(
              colors: [color.withOpacity(.5), color, const Color(0xFFECC96A)],
              startAngle: s,
              endAngle: s + 2 * math.pi,
            ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 12
            ..strokeCap = StrokeCap.round);

      final ea = s + 2 * math.pi * pct;
      canvas.drawCircle(
          Offset(cx + r * math.cos(ea), cy + r * math.sin(ea)),
          8.5,
          Paint()
            ..color = const Color(0xFFECC96A)
            ..style = PaintingStyle.fill);
      canvas.drawCircle(
          Offset(cx + r * math.cos(ea), cy + r * math.sin(ea)),
          8.5,
          Paint()
            ..color = const Color(0xFFECC96A).withOpacity(.5 * pulse)
            ..style = PaintingStyle.fill
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10));
    }
  }

  @override
  bool shouldRepaint(_ArcPainter o) => o.pct != pct || o.pulse != pulse;
}

// ─────────────────────────────────────────────────────────────────────────────
// GEO BACKGROUND
// ─────────────────────────────────────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final double rot;
  final Color color;
  const _BgPainter({required this.rot, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withOpacity(.025)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .5;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rot * .005);
    canvas.translate(-size.width / 2, -size.height / 2);
    const cell = 72.0;
    for (int r = -1; r < (size.height / cell).ceil() + 2; r++) {
      for (int c = -1; c < (size.width / cell).ceil() + 2; c++) {
        final cx = c * cell + (r.isOdd ? cell / 2 : 0.0);
        _oct(canvas, Offset(cx, r * cell.toDouble()), cell * .3, p);
      }
    }
    canvas.restore();
  }

  void _oct(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final a = (i * math.pi / 8) - math.pi / 2;
      final rad = i.isEven ? r : r * .42;
      i == 0
          ? path.moveTo(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a))
          : path.lineTo(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_BgPainter o) => o.rot != rot;
}
