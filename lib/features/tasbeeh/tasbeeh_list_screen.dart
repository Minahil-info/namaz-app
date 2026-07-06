import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';

import 'package:deen_connect/data/models/tasbeeh_model.dart';
import 'package:deen_connect/features/tasbeeh/add_tasbeeh_screen.dart';
import 'package:deen_connect/features/tasbeeh/tasbeeh_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// COLOR TOKENS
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
// FILTER ENUM
// ─────────────────────────────────────────────────────────────────────────────
enum _Filter { all, active, completed, streak }

// ─────────────────────────────────────────────────────────────────────────────
// TASBEEH LIST SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class TasbeehListScreen extends StatefulWidget {
  const TasbeehListScreen({super.key});
  @override
  State<TasbeehListScreen> createState() => _TasbeehListScreenState();
}

class _TasbeehListScreenState extends State<TasbeehListScreen>
    with TickerProviderStateMixin {
  // ── State ─────────────────────────────────────────────────────────────────
  late Box<Tasbeeh> _box;
  List<Tasbeeh> _all = [];
  List<Tasbeeh> _filtered = [];
  bool _loading = true;
  _Filter _filter = _Filter.all;
  String _search = '';

  // ── Animations ─────────────────────────────────────────────────────────────
  late final AnimationController _pulseCtrl;
  late final AnimationController _shimCtrl;
  late final AnimationController _bgCtrl;

  late final Animation<double> _pulse;
  late final Animation<double> _shim;
  late final Animation<double> _bgRot;

  final _searchCtrl = TextEditingController();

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
    _bgCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    try {
      _box = await Hive.openBox<Tasbeeh>('tasbeehBox');
      await _load();
      _box.watch().listen((_) => _load());
      if (mounted) setState(() => _loading = false);
    } catch (e) {
      debugPrint('[List] init: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _load() async {
    if (!mounted) return;
    final items = _box.values.toList();
    // Sort: streak desc, then name
    items.sort((a, b) {
      final sd = (b.streakDays ?? 0).compareTo(a.streakDays ?? 0);
      return sd != 0
          ? sd
          : a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    setState(() {
      _all = items;
      _applyFilter();
    });
  }

  void _applyFilter() {
    List<Tasbeeh> result = List.from(_all);
    // Search
    if (_search.isNotEmpty) {
      result = result
          .where((t) =>
              t.name.toLowerCase().contains(_search.toLowerCase()) ||
              t.arabicText.toLowerCase().contains(_search.toLowerCase()))
          .toList();
    }
    // Filter tab
    switch (_filter) {
      case _Filter.active:
        result = result.where((t) => t.currentCount < t.targetCount).toList();
        break;
      case _Filter.completed:
        result = result.where((t) => t.currentCount >= t.targetCount).toList();
        break;
      case _Filter.streak:
        result = result.where((t) => (t.streakDays ?? 0) > 0).toList();
        result.sort((a, b) => (b.streakDays ?? 0).compareTo(a.streakDays ?? 0));
        break;
      default:
        break;
    }
    _filtered = result;
  }

  Future<void> _delete(Tasbeeh t, int index) async {
    HapticFeedback.mediumImpact();
    await t.delete();
    setState(() => _filtered.removeAt(index));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${t.name} deleted',
            style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: _C.bgCardUp,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
    }
  }

  Future<void> _reset(Tasbeeh t) async {
    setState(() {
      t.currentCount = 0;
      t.lastUpdated = DateTime.now();
    });
    await t.save();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${t.name} reset',
            style: const TextStyle(fontFamily: 'Poppins')),
        backgroundColor: _C.bgCardUp,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ));
    }
  }

  Future<void> _markDone(Tasbeeh t) async {
    setState(() {
      t.currentCount = t.targetCount;
      t.lastUpdated = DateTime.now();
    });
    await t.save();
  }

  double _pct(Tasbeeh t) =>
      t.targetCount > 0 ? (t.currentCount / t.targetCount).clamp(.0, 1.0) : .0;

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
                            radius: .65,
                            colors: [
                      _C.gold.withOpacity(.07 * _pulse.value),
                      Colors.transparent
                    ])))),
        _loading ? _buildLoading() : _buildBody(),
      ]),
    );
  }

  Widget _buildFAB() => GestureDetector(
        onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const AddTasbeehScreen()))
            .then((_) => _load()),
        child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    colors: [_C.goldDk, _C.gold, _C.goldLt]),
                boxShadow: [
                  BoxShadow(
                      color: _C.gold.withOpacity(.40),
                      blurRadius: 22,
                      offset: const Offset(0, 6)),
                  const BoxShadow(color: Colors.black, blurRadius: 10),
                ]),
            child: const Icon(Icons.add_rounded,
                color: Color(0xFF080808), size: 26)),
      );

  Widget _buildLoading() => const Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(
            width: 44,
            height: 44,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, valueColor: AlwaysStoppedAnimation(_C.gold))),
        SizedBox(height: 14),
        Text('Loading tasbeehs…',
            style: TextStyle(
                color: _C.textMut, fontSize: 13, fontFamily: 'Poppins')),
      ]));

  Widget _buildBody() {
    return RefreshIndicator(
      color: _C.gold,
      backgroundColor: _C.bgCard,
      onRefresh: _load,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList(
                delegate: SliverChildListDelegate([
              _buildSearch(),
              const SizedBox(height: 12),
              _buildFilterTabs(),
              const SizedBox(height: 16),
              _buildSummaryStrip(),
              const SizedBox(height: 16),
              if (_filtered.isEmpty)
                _buildEmpty()
              else
                ..._filtered
                    .asMap()
                    .entries
                    .map((e) => _buildCard(e.value, e.key)),
            ])),
          ),
        ],
      ),
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 130,
      pinned: true,
      floating: false,
      backgroundColor: _C.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      systemOverlayStyle:
          const SystemUiOverlayStyle(statusBarIconBrightness: Brightness.light),
      title: Row(children: [
        GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(.07),
                  border: Border.all(color: Colors.white.withOpacity(.12))),
              child: const Icon(Icons.arrow_back_ios_new_rounded,
                  color: _C.textSec, size: 14)),
        ),
        const SizedBox(width: 12),
        Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('All Tasbeehs',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      fontFamily: 'Poppins')),
              Text('${_filtered.length} items',
                  style: const TextStyle(
                      color: _C.textMut, fontSize: 10, fontFamily: 'Poppins')),
            ]),
      ]),
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: _buildHeaderBg(),
      ),
    );
  }

  Widget _buildHeaderBg() {
    return Container(
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF0C0907), Color(0xFF080808)])),
      child: SafeArea(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          AnimatedBuilder(
              animation: _shimCtrl,
              builder: (_, __) => Text('التَّسْبِيح',
                  style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 14,
                      height: 1.6,
                      foreground: Paint()
                        ..shader = LinearGradient(
                          begin: Alignment(_shim.value - 1, 0),
                          end: Alignment(_shim.value + 1, 0),
                          colors: const [
                            _C.goldDk,
                            _C.gold,
                            _C.goldLt,
                            _C.gold,
                            _C.goldDk
                          ],
                        ).createShader(const Rect.fromLTWH(0, 0, 200, 30))))),
          const SizedBox(height: 6),
          const Text('All Tasbeehs',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -.5,
                  fontFamily: 'Poppins')),
          Text(DateFormat('EEE, dd MMMM').format(DateTime.now()),
              style: const TextStyle(
                  color: _C.textSec, fontSize: 12, fontFamily: 'Poppins')),
        ]),
      )),
    );
  }

  // ── Search bar ────────────────────────────────────────────────────────────
  Widget _buildSearch() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: _C.bgCard,
          border: Border.all(color: _C.border)),
      child: Row(children: [
        const SizedBox(width: 14),
        const Icon(Icons.search_rounded, color: _C.textMut, size: 18),
        const SizedBox(width: 10),
        Expanded(
            child: TextField(
          controller: _searchCtrl,
          style: const TextStyle(
              color: Colors.white, fontFamily: 'Poppins', fontSize: 13),
          decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'Search tasbeeh…',
              hintStyle: TextStyle(
                  color: _C.textMut, fontFamily: 'Poppins', fontSize: 13)),
          onChanged: (v) => setState(() {
            _search = v;
            _applyFilter();
          }),
        )),
        if (_search.isNotEmpty)
          GestureDetector(
              onTap: () {
                _searchCtrl.clear();
                setState(() {
                  _search = '';
                  _applyFilter();
                });
              },
              child: const Padding(
                  padding: EdgeInsets.all(12),
                  child:
                      Icon(Icons.close_rounded, color: _C.textMut, size: 16))),
      ]),
    );
  }

  // ── Filter tabs ───────────────────────────────────────────────────────────
  Widget _buildFilterTabs() {
    final tabs = [
      (_Filter.all, 'All', '📿'),
      (_Filter.active, 'Active', '⏳'),
      (_Filter.completed, 'Done', '✅'),
      (_Filter.streak, 'Streaks', '🔥'),
    ];
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final t = tabs[i];
          final active = _filter == t.$1;
          return GestureDetector(
            onTap: () => setState(() {
              _filter = t.$1;
              _applyFilter();
            }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: active
                      ? const LinearGradient(colors: [_C.goldDk, _C.gold])
                      : null,
                  color: active ? null : _C.bgCard,
                  border: Border.all(color: active ? _C.gold : _C.border)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(t.$3, style: TextStyle(fontSize: active ? 13 : 11)),
                const SizedBox(width: 5),
                Text(t.$2,
                    style: TextStyle(
                        color: active ? const Color(0xFF080808) : _C.textSec,
                        fontSize: 11,
                        fontWeight: active ? FontWeight.w800 : FontWeight.w500,
                        fontFamily: 'Poppins')),
              ]),
            ),
          );
        },
      ),
    );
  }

  // ── Summary strip ─────────────────────────────────────────────────────────
  Widget _buildSummaryStrip() {
    final done = _all.where((t) => t.currentCount >= t.targetCount).length;
    final streaks = _all.where((t) => (t.streakDays ?? 0) > 0).length;
    return Row(children: [
      _stripStat('${_all.length}', 'Total'),
      const SizedBox(width: 8),
      _stripStat('$done', 'Done'),
      const SizedBox(width: 8),
      _stripStat('$streaks', 'Streaks'),
      const SizedBox(width: 8),
      _stripStat('${_filtered.length}', 'Showing'),
    ]);
  }

  Widget _stripStat(String val, String lbl) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: _C.bgCard,
              border: Border.all(color: _C.border)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(val,
                style: const TextStyle(
                    color: _C.gold,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    fontFamily: 'Poppins')),
            Text(lbl,
                style: const TextStyle(
                    color: _C.textMut,
                    fontSize: 9,
                    letterSpacing: .5,
                    fontFamily: 'Poppins')),
          ]),
        ),
      );

  // ── Individual card ───────────────────────────────────────────────────────
  Widget _buildCard(Tasbeeh t, int index) {
    final c = Color(t.colorValue);
    final pct = _pct(t);
    final done = pct >= 1.0;
    final streak = t.streakDays ?? 0;

    return Dismissible(
      key: Key(t.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: _C.danger.withOpacity(.15),
            border: Border.all(color: _C.danger.withOpacity(.4))),
        child: const Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.delete_rounded, color: _C.danger, size: 22),
          SizedBox(height: 2),
          Text('Delete',
              style: TextStyle(
                  color: _C.danger,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'Poppins')),
        ]),
      ),
      confirmDismiss: (_) async {
        bool confirm = false;
        await showDialog(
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
                      const Text('Delete Tasbeeh',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins')),
                      const SizedBox(height: 10),
                      Text('"${t.name}" ko delete karna chahte hain?',
                          style: const TextStyle(
                              color: _C.textSec,
                              fontSize: 13,
                              fontFamily: 'Poppins')),
                      const SizedBox(height: 20),
                      Row(children: [
                        Expanded(
                            child: GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                  confirm = false;
                                },
                                child: Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: _C.border)),
                                    child: const Center(
                                        child: Text('Cancel',
                                            style: TextStyle(
                                                color: _C.textSec,
                                                fontFamily: 'Poppins')))))),
                        const SizedBox(width: 10),
                        Expanded(
                            child: GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                  confirm = true;
                                },
                                child: Container(
                                    height: 44,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: _C.danger.withOpacity(.12),
                                        border: Border.all(
                                            color: _C.danger.withOpacity(.5))),
                                    child: const Center(
                                        child: Text('Delete',
                                            style: TextStyle(
                                                color: _C.danger,
                                                fontWeight: FontWeight.w700,
                                                fontFamily: 'Poppins')))))),
                      ]),
                    ]),
              )),
        );
        return confirm;
      },
      onDismissed: (_) => _delete(t, index),
      child: GestureDetector(
        onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => TasbeehScreen(tasbeeh: t)))
            .then((_) => _load()),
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
                          _C.success.withOpacity(.14),
                          _C.bgCard,
                          _C.success.withOpacity(.03)
                        ])
                  : LinearGradient(
                      begin: const Alignment(-1, -.5),
                      end: const Alignment(1, .5),
                      colors: [
                          c.withOpacity(.14),
                          _C.bgCard,
                          c.withOpacity(.03)
                        ]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: done ? _C.success.withOpacity(.4) : c.withOpacity(.3)),
              boxShadow: [
                BoxShadow(
                    color:
                        (done ? _C.success : c).withOpacity(.1 * _pulse.value),
                    blurRadius: 20,
                    offset: const Offset(0, 4)),
                const BoxShadow(color: Colors.black, blurRadius: 8),
              ],
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                // Icon
                _icon3d('📿', c, 44),
                const SizedBox(width: 12),
                // Name + badges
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
                        if (done) _badge('✓ Done', _C.success),
                        if (streak > 0 && !done)
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            const Text('🔥', style: TextStyle(fontSize: 13)),
                            const SizedBox(width: 2),
                            Text('$streak',
                                style: const TextStyle(
                                    color: Color(0xFFFFAA6B),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Poppins')),
                          ]),
                      ]),
                      Text(t.arabicText,
                          style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 15,
                              height: 1.4,
                              color: c.withOpacity(.75))),
                    ])),
                // Context menu
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert_rounded,
                      color: c.withOpacity(.6), size: 18),
                  color: _C.bgCardUp,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: const BorderSide(color: _C.border)),
                  onSelected: (v) {
                    if (v == 'reset') _reset(t);
                    if (v == 'done') _markDone(t);
                    if (v == 'delete') _delete(t, index);
                  },
                  itemBuilder: (_) => [
                    _menuItem('done', Icons.check_circle_rounded, _C.success,
                        'Mark Done'),
                    _menuItem('reset', Icons.refresh_rounded, _C.gold, 'Reset'),
                    _menuItem(
                        'delete', Icons.delete_rounded, _C.danger, 'Delete'),
                  ],
                ),
              ]),
              const SizedBox(height: 10),
              // Progress bar + count
              Row(children: [
                Expanded(
                    child: Stack(children: [
                  Container(
                      height: 6,
                      decoration: BoxDecoration(
                          color: _C.border,
                          borderRadius: BorderRadius.circular(3))),
                  FractionallySizedBox(
                    widthFactor: pct,
                    child: Container(
                        height: 6,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            gradient: LinearGradient(
                                colors: done
                                    ? [_C.success, _C.success.withOpacity(.7)]
                                    : [c, c.withOpacity(.6)]),
                            boxShadow: [
                              BoxShadow(
                                  color:
                                      (done ? _C.success : c).withOpacity(.4),
                                  blurRadius: 5)
                            ])),
                  ),
                ])),
                const SizedBox(width: 10),
                Text('${t.currentCount}/${t.targetCount}',
                    style: const TextStyle(
                        color: _C.textMut,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'Poppins')),
                const SizedBox(width: 4),
                Text('(${(pct * 100).toInt()}%)',
                    style: TextStyle(
                        color: done ? _C.success : c,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins')),
              ]),
              // Last updated
              ...[
                const SizedBox(height: 5),
                Text(
                    'Last: ${DateFormat('MMM d, h:mm a').format(t.lastUpdated)}',
                    style: const TextStyle(
                        color: _C.textMut, fontSize: 9, fontFamily: 'Poppins')),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  // ── Empty state ───────────────────────────────────────────────────────────
  Widget _buildEmpty() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(
              colors: [Color(0xFF1C1608), Color(0xFF111111)]),
          border: Border.all(color: _C.bdrGold)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('📿', style: TextStyle(fontSize: 44)),
        const SizedBox(height: 12),
        Text(
            _search.isNotEmpty
                ? 'No results for "$_search"'
                : 'Koi tasbeeh nahi mili',
            style: const TextStyle(
                color: _C.textSec, fontSize: 13, fontFamily: 'Poppins')),
        const SizedBox(height: 12),
        if (_search.isEmpty)
          GestureDetector(
            onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddTasbeehScreen()))
                .then((_) => _load()),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(colors: [_C.goldDk, _C.gold])),
              child: const Text('+ New Tasbeeh',
                  style: TextStyle(
                      color: Color(0xFF080808),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                      fontFamily: 'Poppins')),
            ),
          ),
      ]),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Widget _badge(String text, Color c) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: c.withOpacity(.12),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.withOpacity(.4))),
      child: Text(text,
          style: TextStyle(
              color: c,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              fontFamily: 'Poppins')));

  PopupMenuItem<String> _menuItem(
          String v, IconData icon, Color c, String lbl) =>
      PopupMenuItem(
          value: v,
          child: Row(children: [
            Icon(icon, color: c, size: 16),
            const SizedBox(width: 10),
            Text(lbl,
                style: TextStyle(
                    color: c,
                    fontSize: 13,
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600)),
          ]));

  Widget _icon3d(String emoji, Color c, double sz) => Stack(
        alignment: Alignment.center,
        children: [
          Container(
              width: sz + 14,
              height: sz + 14,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                      colors: [c.withOpacity(.12), Colors.transparent]))),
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
                    BoxShadow(color: c.withOpacity(.18), blurRadius: 12),
                    const BoxShadow(color: Colors.black, blurRadius: 5),
                  ]),
              child: Center(
                  child: Text(emoji, style: TextStyle(fontSize: sz * .44)))),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// GEO BG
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
