import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'dart:ui' as ui;
import 'package:deen_connect/data/models/tasbeeh_model.dart';
import 'package:deen_connect/features/tasbeeh/add_tasbeeh_screen.dart';
import 'package:deen_connect/features/tasbeeh/tasbeeh_screen.dart';
import 'package:deen_connect/features/tasbeeh/tasbeeh_list_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// OBSIDIAN GOLD TOKENS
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
  static const success = Color(0xFF4A9070);
  static const danger = Color(0xFFCC6040);
}

// ─────────────────────────────────────────────────────────────────────────────
// TASBEEH DASHBOARD
// ─────────────────────────────────────────────────────────────────────────────
class TasbeehDashboard extends StatefulWidget {
  const TasbeehDashboard({super.key});
  @override
  State<TasbeehDashboard> createState() => _TasbeehDashboardState();
}

class _TasbeehDashboardState extends State<TasbeehDashboard>
    with TickerProviderStateMixin {
  // ── State ─────────────────────────────────────────────────────────────────
  late Box<Tasbeeh> _box;
  List<Tasbeeh> _list = [];
  bool _loading = true;
  String _error = '';
  String _userName = 'Habib';

  // Stats
  int _totalCount = 0;
  int _completedToday = 0;
  int _dayStreak = 0;
  int _maxStreak = 0;
  double _todayPct = 0;

  // ── Animations ─────────────────────────────────────────────────────────────
  late final AnimationController _pulseCtrl;
  late final AnimationController _shimCtrl;
  late final AnimationController _entryCtrl;
  late final AnimationController _bgCtrl;

  late final Animation<double> _pulse;
  late final Animation<double> _shim;
  late final Animation<double> _bgRot;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light));

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: .35, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _shimCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat();
    _shim = Tween<double>(begin: -2.0, end: 2.0).animate(_shimCtrl);

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..forward();

    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 90))
          ..repeat();
    _bgRot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgCtrl);

    _init();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _shimCtrl.dispose();
    _entryCtrl.dispose();
    _bgCtrl.dispose();
    super.dispose();
  }

  // ── Data ──────────────────────────────────────────────────────────────────
  Future<void> _init() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      _userName = user?.displayName?.split(' ').first ?? 'Habib';
      _box = await Hive.openBox<Tasbeeh>('tasbeehBox');
      await _loadData();
      _box.watch().listen((_) => _loadData());
      if (mounted) setState(() => _loading = false);
      // Check streak warning for any tasbeeh
      WidgetsBinding.instance.addPostFrameCallback((_) => _checkAllStreaks());
    } catch (e) {
      debugPrint('[Dashboard] init: $e');
      if (mounted) {
        setState(() {
          _error = 'Failed to load';
          _loading = false;
        });
      }
    }
  }

  Future<void> _loadData() async {
    try {
      final items = _box.values.toList();
      final prefBox = await Hive.openBox('tasbeeh_preferences');
      final now = DateTime.now();
      final todayKey = '${now.year}-${now.month}-${now.day}';

      int total = 0, completed = 0, maxStreak = 0;
      double totalPct = 0;
      int pctCount = 0;

      for (final t in items) {
        total += t.currentCount;
        if (t.targetCount > 0 && t.currentCount >= t.targetCount) completed++;
        final s = t.streakDays ?? 0;
        if (s > maxStreak) maxStreak = s;
        if (t.targetCount > 0) {
          totalPct += (t.currentCount / t.targetCount).clamp(.0, 1.0);
          pctCount++;
        }
      }

      // Day streak
      int streak = 0;
      for (int i = 0; i < 60; i++) {
        final d = now.subtract(Duration(days: i));
        final k = '${d.year}-${d.month}-${d.day}';
        if (prefBox.get('daily_progress_$k', defaultValue: 0) > 0) {
          streak++;
        } else {
          break;
        }
      }

      if (!mounted) return;
      setState(() {
        _list = items;
        _totalCount = total;
        _completedToday = completed;
        _dayStreak = streak;
        _maxStreak = maxStreak;
        _todayPct = pctCount > 0 ? totalPct / pctCount : 0;
      });
    } catch (e) {
      debugPrint('[Dashboard] loadData: $e');
    }
  }

  void _checkAllStreaks() {
    final hour = DateTime.now().hour;
    if (hour < 20 || !mounted) return;
    final midnight = DateTime(
        DateTime.now().year, DateTime.now().month, DateTime.now().day + 1);
    final hrs = midnight.difference(DateTime.now()).inHours;
    final mins = midnight.difference(DateTime.now()).inMinutes % 60;

    for (final t in _list) {
      final streak = t.streakDays ?? 0;
      if (streak > 0 && t.currentCount < t.targetCount) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const Text('🔥', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 10),
            Expanded(
                child: Text(
                    '${t.name}: $streak-day streak will end in ${hrs}h ${mins}m!',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins'))),
          ]),
          backgroundColor: _C.danger,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 6),
        ));
        break; // show once
      }
    }
  }

  void _goAdd() {
    Navigator.push(context,
            MaterialPageRoute(builder: (_) => const AddTasbeehScreen()))
        .then((_) => _loadData());
  }

  void _goList() {
    Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TasbeehListScreen()))
        .then((_) => _loadData());
  }

  void _goTasbeeh(Tasbeeh t) {
    Navigator.push(context,
            MaterialPageRoute(builder: (_) => TasbeehScreen(tasbeeh: t)))
        .then((_) => _loadData());
  }

  double _pct(Tasbeeh t) =>
      t.targetCount > 0 ? (t.currentCount / t.targetCount).clamp(.0, 1.0) : .0;

  Color _itemColor(Tasbeeh t) => Color(t.colorValue);

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      floatingActionButton: _buildFAB(),
      body: Stack(children: [
        AnimatedBuilder(
            animation: _bgRot,
            builder: (_, __) => CustomPaint(
                painter: _BgPainter(rot: _bgRot.value),
                size: MediaQuery.of(context).size)),
        AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) => Container(
                    decoration: BoxDecoration(
                        gradient: RadialGradient(
                            center: const Alignment(0, -.85),
                            radius: .7,
                            colors: [
                      _C.gold.withOpacity(.09 * _pulse.value),
                      Colors.transparent
                    ])))),
        if (_loading)
          _buildLoading()
        else if (_error.isNotEmpty)
          _buildError()
        else
          _buildBody(),
      ]),
    );
  }

  Widget _buildFAB() => AnimatedBuilder(
        animation: _shimCtrl,
        builder: (_, __) => GestureDetector(
          onTap: _goAdd,
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    begin: Alignment(_shim.value - 1, 0),
                    end: Alignment(_shim.value + 1, 0),
                    colors: const [
                      _C.goldDk,
                      _C.gold,
                      _C.goldLt,
                      _C.gold,
                      _C.goldDk
                    ]),
                boxShadow: [
                  BoxShadow(
                      color: _C.gold.withOpacity(.45),
                      blurRadius: 24,
                      offset: const Offset(0, 6)),
                  const BoxShadow(color: Colors.black, blurRadius: 10),
                ]),
            child: const Icon(Icons.add_rounded,
                color: Color(0xFF080808), size: 28),
          ),
        ),
      );

  // ── Loading ───────────────────────────────────────────────────────────────
  Widget _buildLoading() => const Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(_C.gold))),
        SizedBox(height: 16),
        Text('Loading dashboard…',
            style: TextStyle(
                color: _C.textMut, fontSize: 13, fontFamily: 'Poppins')),
      ]));

  Widget _buildError() => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('⚠️', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 12),
        Text(_error,
            style: const TextStyle(color: _C.textSec, fontFamily: 'Poppins')),
        const SizedBox(height: 16),
        GestureDetector(onTap: _init, child: _goldPill('Retry')),
      ]));

  // ── Body ──────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    return RefreshIndicator(
      color: _C.gold,
      backgroundColor: _C.bgCard,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList(
                delegate: SliverChildListDelegate([
              // ─ Stats grid
              _buildStatsGrid(),
              const SizedBox(height: 20),
              // ─ Overall progress arc
              _buildProgressCard(),
              const SizedBox(height: 20),
              // ─ Today's tasbeehs
              _label('Today\'s Dhikr', action: 'See All', onAction: _goList),
              const SizedBox(height: 12),
              if (_list.isEmpty)
                _buildEmpty()
              else
                ..._list.take(5).map((t) => _buildTasbeehCard(t)),
              const SizedBox(height: 20),
              // ─ Quick actions
              _buildQuickActions(),
            ])),
          ),
        ],
      ),
    );
  }

  // ── SliverAppBar ──────────────────────────────────────────────────────────
  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 168,
      pinned: true,
      backgroundColor: _C.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      systemOverlayStyle:
          const SystemUiOverlayStyle(statusBarIconBrightness: Brightness.light),
      title: _collapsedTitle(),
      actions: [
        GestureDetector(
            onTap: _loadData,
            child: Container(
                width: 36,
                height: 36,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(.07),
                    border: Border.all(color: Colors.white.withOpacity(.12))),
                child: const Icon(Icons.refresh_rounded,
                    color: _C.textSec, size: 18))),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: _buildHeaderBg(),
      ),
    );
  }

  Widget _collapsedTitle() => Row(children: [
        const Text('📿', style: TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Tasbeeh',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      fontFamily: 'Poppins')),
              Text(DateFormat('EEE, dd MMM').format(DateTime.now()),
                  style: const TextStyle(
                      color: _C.textMut, fontSize: 10, fontFamily: 'Poppins')),
            ]),
      ]);

  Widget _buildHeaderBg() {
    return AnimatedBuilder(
      animation: Listenable.merge([_shimCtrl, _pulseCtrl]),
      builder: (_, __) => Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0C0907), Color(0xFF080808)])),
        child: SafeArea(
            child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('',
                  style: TextStyle(
                      fontFamily: 'Amiri',
                      color: _C.gold,
                      fontSize: 13,
                      height: 1.6)),
              AnimatedBuilder(
                  animation: _shimCtrl,
                  builder: (_, __) => Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(
                                begin: Alignment(_shim.value - 1, 0),
                                end: Alignment(_shim.value + 1, 0),
                                colors: const [
                                  _C.goldDk,
                                  _C.gold,
                                  _C.goldLt,
                                  _C.gold,
                                  _C.goldDk
                                ])),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          const Text('🔥', style: TextStyle(fontSize: 11)),
                          const SizedBox(width: 4),
                          Text('$_dayStreak day streak',
                              style: const TextStyle(
                                  color: Color(0xFF080808),
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Poppins')),
                        ]),
                      )),
            ]),
            const SizedBox(height: 10),
            RichText(
                text: TextSpan(children: [
              const TextSpan(
                  text: 'Assalamu Alaikum, ',
                  style: TextStyle(
                      color: _C.textSec, fontSize: 14, fontFamily: 'Poppins')),
              TextSpan(
                  text: '$_userName 👋',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins')),
            ])),
            const SizedBox(height: 4),
            Text('$_completedToday of ${_list.length} tasbeehs done today',
                style: const TextStyle(
                    color: _C.textSec, fontSize: 12, fontFamily: 'Poppins')),
          ]),
        )),
      ),
    );
  }

  // ── Stats grid — 4 cards ──────────────────────────────────────────────────
  Widget _buildStatsGrid() {
    final stats = [
      ('Total', '$_totalCount', '📿', _C.gold),
      ('Done Today', '$_completedToday', '✅', _C.success),
      ('Day Streak', '$_dayStreak', '🔥', _C.danger),
      ('Max Streak', '$_maxStreak', '🏆', const Color(0xFF7060A8)),
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 4,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 2.2),
      itemBuilder: (_, i) {
        final s = stats[i];
        return FadeTransition(
          opacity: Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
              parent: _entryCtrl,
              curve:
                  Interval(.2 + i * .12, .6 + i * .08, curve: Curves.easeIn))),
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                    begin: const Alignment(-1, -.8),
                    end: const Alignment(1, .8),
                    colors: [
                      (s.$4).withOpacity(.15),
                      _C.bgCard,
                      (s.$4).withOpacity(.05)
                    ]),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: (s.$4).withOpacity(.3), width: 1.2),
                boxShadow: [
                  BoxShadow(
                      color: (s.$4).withOpacity(.12 * _pulse.value),
                      blurRadius: 16),
                  const BoxShadow(color: Colors.black, blurRadius: 6),
                ],
              ),
              child: Row(children: [
                Text(s.$3, style: const TextStyle(fontSize: 24)),
                const SizedBox(width: 10),
                Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s.$2,
                          style: TextStyle(
                              color: s.$4,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              fontFamily: 'Poppins')),
                      Text(s.$1,
                          style: const TextStyle(
                              color: _C.textMut,
                              fontSize: 10,
                              letterSpacing: .5,
                              fontFamily: 'Poppins')),
                    ]),
              ]),
            ),
          ),
        );
      },
    );
  }

  // ── Progress arc card ─────────────────────────────────────────────────────
  Widget _buildProgressCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _C.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _C.bdrGold),
        boxShadow: const [BoxShadow(color: Colors.black, blurRadius: 14)],
      ),
      child: Row(children: [
        // Arc
        SizedBox(
            width: 100,
            height: 100,
            child: AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) => CustomPaint(
                    painter: _ArcPainter(pct: _todayPct, pulse: _pulse.value),
                    size: const Size(100, 100)))),
        const SizedBox(width: 20),
        // Details
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Today\'s Progress',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins')),
          const SizedBox(height: 6),
          Text('${(_todayPct * 100).toInt()}% complete',
              style: const TextStyle(
                  color: _C.textSec, fontSize: 12, fontFamily: 'Poppins')),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(children: [
              Container(height: 6, color: _C.border),
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                height: 6,
                width: (MediaQuery.of(context).size.width - 220) * _todayPct,
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [_C.goldDk, _C.gold, _C.goldLt]),
                    boxShadow: [
                      BoxShadow(color: _C.gold.withOpacity(.4), blurRadius: 6)
                    ]),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Text('$_completedToday/${_list.length} tasbeehs done',
              style: const TextStyle(
                  color: _C.textMut, fontSize: 10, fontFamily: 'Poppins')),
        ])),
      ]),
    );
  }

  // ── Tasbeeh card in dashboard ─────────────────────────────────────────────
  Widget _buildTasbeehCard(Tasbeeh t) {
    final c = _itemColor(t);
    final pct = _pct(t);
    final done = pct >= 1.0;
    final streak = t.streakDays ?? 0;

    return GestureDetector(
      onTap: () => _goTasbeeh(t),
      child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (_, __) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            gradient: done
                ? LinearGradient(
                    begin: const Alignment(-1, -.5),
                    end: const Alignment(1, .5),
                    colors: [
                        _C.success.withOpacity(.15),
                        _C.bgCard,
                        _C.success.withOpacity(.04)
                      ])
                : LinearGradient(
                    begin: const Alignment(-1, -.5),
                    end: const Alignment(1, .5),
                    colors: [
                        c.withOpacity(.12),
                        _C.bgCard,
                        c.withOpacity(.03)
                      ]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: done ? _C.success.withOpacity(.4) : c.withOpacity(.3),
                width: 1.2),
            boxShadow: [
              BoxShadow(
                  color: (done ? _C.success : c).withOpacity(.1 * _pulse.value),
                  blurRadius: 20,
                  offset: const Offset(0, 4)),
              const BoxShadow(color: Colors.black, blurRadius: 8),
            ],
          ),
          child: Row(children: [
            // 3D icon
            _icon3d('📿', c, 48),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Expanded(
                        child: Text(t.name,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'Poppins'))),
                    if (done)
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              color: _C.success.withOpacity(.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: _C.success.withOpacity(.4))),
                          child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_rounded,
                                    color: _C.success, size: 12),
                                SizedBox(width: 4),
                                Text('Done',
                                    style: TextStyle(
                                        color: _C.success,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        fontFamily: 'Poppins')),
                              ])),
                    if (streak > 0 && !done) ...[
                      const Text('🔥', style: TextStyle(fontSize: 13)),
                      const SizedBox(width: 2),
                      Text('$streak',
                          style: const TextStyle(
                              color: Color(0xFFFFAA6B),
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              fontFamily: 'Poppins')),
                    ],
                  ]),
                  const SizedBox(height: 4),
                  // Arabic text
                  Text(t.arabicText,
                      style: TextStyle(
                          fontFamily: 'Amiri',
                          fontSize: 14,
                          height: 1.4,
                          color: c.withOpacity(.7))),
                  const SizedBox(height: 6),
                  // Progress bar
                  Row(children: [
                    Expanded(
                        child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: Stack(children: [
                        Container(height: 5, color: _C.border),
                        FractionallySizedBox(
                            widthFactor: pct,
                            child: Container(
                                height: 5,
                                decoration: BoxDecoration(
                                    gradient: LinearGradient(colors: [
                                      done ? _C.success : c,
                                      done ? _C.success : c.withOpacity(.6)
                                    ]),
                                    boxShadow: [
                                      BoxShadow(
                                          color: (done ? _C.success : c)
                                              .withOpacity(.4),
                                          blurRadius: 4)
                                    ]))),
                      ]),
                    )),
                    const SizedBox(width: 10),
                    Text('${t.currentCount}/${t.targetCount}',
                        style: TextStyle(
                            color: done ? _C.success : _C.textMut,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Poppins')),
                  ]),
                ])),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded,
                color: c.withOpacity(.5), size: 20),
          ]),
        ),
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmpty() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
              colors: [Color(0xFF1C1608), Color(0xFF111111)]),
          border: Border.all(color: _C.bdrGold)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('📿', style: TextStyle(fontSize: 40)),
        const SizedBox(height: 12),
        const Text('Koi tasbeeh nahi hai abhi',
            style: TextStyle(
                color: _C.textSec, fontSize: 13, fontFamily: 'Poppins')),
        const SizedBox(height: 8),
        GestureDetector(onTap: _goAdd, child: _goldPill('+ Start Dhikr')),
      ]),
    );
  }

  // ── Quick actions 2×2 ─────────────────────────────────────────────────────
  Widget _buildQuickActions() {
    final actions = [
      ('New Tasbeeh', Icons.add_circle_rounded, _C.success, _goAdd),
      ('All Tasbeehs', Icons.list_rounded, const Color(0xFF5580A8), _goList),
      ('Daily Report', Icons.bar_chart_rounded, _C.gold, _showReport),
      ('Streak Info', Icons.local_fire_department, _C.danger, _showStreakInfo),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _label('Quick Actions'),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 4,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 2.4),
        itemBuilder: (_, i) {
          final a = actions[i];
          return GestureDetector(
            onTap: a.$4,
            child: Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: _C.bgCard,
                  border: Border.all(color: (a.$3).withOpacity(.3))),
              child:
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(a.$2, color: a.$3, size: 22),
                const SizedBox(width: 8),
                Text(a.$1,
                    style: TextStyle(
                        color: a.$3,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins')),
              ]),
            ),
          );
        },
      ),
    ]);
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────
  void _showReport() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
            color: _C.bgCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: _C.bdrGold, width: 1.5))),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Daily Report 📊',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      fontFamily: 'Poppins')),
              const SizedBox(height: 4),
              Text(DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
                  style: const TextStyle(
                      color: _C.textMut, fontSize: 11, fontFamily: 'Poppins')),
              const SizedBox(height: 18),
              ...[
                ('Total Tasbeehs', '${_list.length}'),
                ('Completed Today', '$_completedToday'),
                ('Total Count', '$_totalCount'),
                ('Day Streak', '$_dayStreak days'),
                ('Max Streak Ever', '$_maxStreak days'),
                ('Today Progress', '${(_todayPct * 100).toInt()}%'),
              ].map((r) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 11),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: _C.bgCardUp,
                        border: Border.all(color: _C.border)),
                    child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(r.$1,
                              style: const TextStyle(
                                  color: _C.textSec,
                                  fontSize: 13,
                                  fontFamily: 'Poppins')),
                          Text(r.$2,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Poppins')),
                        ]),
                  )),
              const SizedBox(height: 10),
              GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                    _goList();
                  },
                  child: Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [_C.goldDk, _C.gold, _C.goldLt]),
                          borderRadius: BorderRadius.circular(14)),
                      child: const Center(
                          child: Text('View All Details',
                              style: TextStyle(
                                  color: Color(0xFF080808),
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Poppins'))))),
            ]),
      ),
    );
  }

  void _showStreakInfo() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
            color: _C.bgCard,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(top: BorderSide(color: _C.bdrGold, width: 1.5))),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(children: [
                Text('🔥', style: TextStyle(fontSize: 28)),
                SizedBox(width: 10),
                Text('Streak Information',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins')),
              ]),
              const SizedBox(height: 18),
              ..._list.map((t) {
                final s = t.streakDays ?? 0;
                final done = t.currentCount >= t.targetCount;
                final c = Color(t.colorValue);
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: _C.bgCardUp,
                      border: Border.all(color: c.withOpacity(.25))),
                  child: Row(children: [
                    Text(s > 0 ? '🔥' : '❄️',
                        style: const TextStyle(fontSize: 20)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(t.name,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Poppins')),
                          Text(s > 0 ? '$s day streak' : 'No streak yet',
                              style: TextStyle(
                                  color: s > 0
                                      ? const Color(0xFFFFAA6B)
                                      : _C.textMut,
                                  fontSize: 11,
                                  fontFamily: 'Poppins')),
                        ])),
                    if (done)
                      const Icon(Icons.check_circle_rounded,
                          color: _C.success, size: 20)
                    else if (s > 0)
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                              color: _C.danger.withOpacity(.1),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: _C.danger.withOpacity(.3))),
                          child: const Text('At Risk',
                              style: TextStyle(
                                  color: _C.danger,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'Poppins'))),
                  ]),
                );
              }),
              const SizedBox(height: 4),
              GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                      width: double.infinity,
                      height: 48,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _C.border)),
                      child: const Center(
                          child: Text('Close',
                              style: TextStyle(
                                  color: _C.textSec, fontFamily: 'Poppins'))))),
            ]),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _label(String text, {String? action, VoidCallback? onAction}) =>
      Row(children: [
        Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_C.goldLt, _C.gold]),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins'))),
        if (action != null && onAction != null)
          GestureDetector(
              onTap: onAction,
              child: Text(action,
                  style: const TextStyle(
                      color: _C.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins'))),
      ]);

  Widget _goldPill(String lbl) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(colors: [_C.goldDk, _C.gold])),
      child: Text(lbl,
          style: const TextStyle(
              color: Color(0xFF080808),
              fontWeight: FontWeight.w700,
              fontSize: 12,
              fontFamily: 'Poppins')));

  Widget _icon3d(String emoji, Color c, double sz) => Stack(
        alignment: Alignment.center,
        children: [
          Container(
              width: sz + 16,
              height: sz + 16,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                      colors: [c.withOpacity(.14), Colors.transparent]))),
          Transform.translate(
              offset: const Offset(2, 3),
              child: Container(
                  width: sz,
                  height: sz,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle, color: c.withOpacity(.06)))),
          Container(
              width: sz,
              height: sz,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                      begin: const Alignment(-.7, -.9),
                      end: const Alignment(.7, .9),
                      colors: [
                        c.withOpacity(.22),
                        _C.bgCard,
                        c.withOpacity(.05)
                      ]),
                  border: Border.all(color: c.withOpacity(.4), width: 1.2),
                  boxShadow: [
                    BoxShadow(color: c.withOpacity(.18), blurRadius: 14),
                    const BoxShadow(
                        color: Colors.black,
                        blurRadius: 6,
                        offset: Offset(0, 3)),
                  ]),
              child: Center(
                  child: Text(emoji, style: TextStyle(fontSize: sz * .42)))),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// ARC PROGRESS PAINTER
// ─────────────────────────────────────────────────────────────────────────────
class _ArcPainter extends CustomPainter {
  final double pct, pulse;
  const _ArcPainter({required this.pct, required this.pulse});

  @override
  void paint(Canvas canvas, Size sz) {
    final cx = sz.width / 2, cy = sz.height / 2;
    final r = sz.width * .44;
    const s = -math.pi * 3 / 4;
    const sw = math.pi * 3 / 2;

    canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        s,
        sw,
        false,
        Paint()
          ..color = const Color(0xFF242424)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round);

    if (pct > .01) {
      canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          s,
          sw * pct,
          false,
          Paint()
            ..color = _C.gold.withOpacity(.25 * pulse)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 12
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
      canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r),
          s,
          sw * pct,
          false,
          Paint()
            ..shader = const SweepGradient(
                    colors: [_C.goldDk, _C.gold, _C.goldLt],
                    startAngle: s,
                    endAngle: s + sw)
                .createShader(
                    Rect.fromCircle(center: Offset(cx, cy), radius: r))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 8
            ..strokeCap = StrokeCap.round);
    }

    // Center text
    final pctText = '${(pct * 100).toInt()}%';
    final tp = TextPainter(
        text: TextSpan(
            text: pctText,
            style: TextStyle(
                color: pct > .5 ? _C.gold : _C.textSec,
                fontSize: 20,
                fontWeight: FontWeight.w900,
                fontFamily: 'Poppins')),
        textDirection: ui.TextDirection.ltr)
      ..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(_ArcPainter o) => o.pct != pct || o.pulse != pulse;
}

// ─────────────────────────────────────────────────────────────────────────────
// GEO BG PAINTER
// ─────────────────────────────────────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final double rot;
  const _BgPainter({required this.rot});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = _C.gold.withOpacity(.022)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .55;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rot * .005);
    canvas.translate(-size.width / 2, -size.height / 2);
    const cell = 70.0;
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
