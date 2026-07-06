import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:adhan/adhan.dart';
import 'package:intl/intl.dart';

import '../../services/prayer_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// OBSIDIAN GOLD — local color tokens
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
  // Prayer accent colours
  static const fajr = Color(0xFF5580A8);
  static const dhuhr = Color(0xFFD4A843);
  static const asr = Color(0xFF4A9070);
  static const maghrib = Color(0xFFCC6040);
  static const isha = Color(0xFF7060A8);
}

// ─────────────────────────────────────────────────────────────────────────────
// PRAYER ROW DATA MODEL
// ─────────────────────────────────────────────────────────────────────────────
class _PRow {
  final String name, arabic, emoji, time;
  final Color color;
  final bool isCurrent, isNext, isPassed, isSalah;
  final bool doneTodayOverride;
  const _PRow({
    required this.name,
    required this.arabic,
    required this.emoji,
    required this.time,
    required this.color,
    this.isCurrent = false,
    this.isNext = false,
    this.isPassed = false,
    this.isSalah = true,
    this.doneTodayOverride = false,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// PRAYER TIMES SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class PrayerTimesScreen extends StatefulWidget {
  const PrayerTimesScreen({super.key});
  @override
  State<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends State<PrayerTimesScreen>
    with TickerProviderStateMixin {
  final _svc = PrayerService();

  // ── State ─────────────────────────────────────────────────────────────────
  PrayerTimes? _pt;
  bool _loading = true;
  Duration _timeLeft = Duration.zero;
  Timer? _timer;
  Map<String, bool> _tracker = {};
  List<_PRow> _rows = [];

  // ── Animation controllers ─────────────────────────────────────────────────
  late final AnimationController _pulseCtrl;
  late final AnimationController _shimCtrl;
  late final AnimationController _entryCtrl;
  late final AnimationController _bgCtrl;
  late final AnimationController _floatCtrl;

  late final Animation<double> _pulse;
  late final Animation<double> _shim;
  late final Animation<double> _bgRot;
  late final Animation<double> _float;
  late final List<Animation<double>> _rowFades;
  late final List<Animation<Offset>> _rowSlides;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);
    _pulse = Tween<double>(
      begin: .3,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _shimCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _shim = Tween<double>(begin: -2.0, end: 2.0).animate(_shimCtrl);

    _entryCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 90),
    )..repeat();
    _bgRot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgCtrl);

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
    _float = Tween<double>(
      begin: -6.0,
      end: 6.0,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    // 6 row stagger animations
    _rowFades = List.generate(
      6,
      (i) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _entryCtrl,
          curve: Interval(.30 + i * .07, .70 + i * .04, curve: Curves.easeIn),
        ),
      ),
    );
    _rowSlides = List.generate(
      6,
      (i) =>
          Tween<Offset>(begin: const Offset(.35, 0), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _entryCtrl,
          curve: Interval(
            .30 + i * .07,
            .70 + i * .04,
            curve: Curves.easeOutCubic,
          ),
        ),
      ),
    );

    _fetch();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _shimCtrl.dispose();
    _entryCtrl.dispose();
    _bgCtrl.dispose();
    _floatCtrl.dispose();
    _timer?.cancel();
    super.dispose();
  }

  // ── Data ──────────────────────────────────────────────────────────────────
  Future<void> _fetch() async {
    if (!mounted) return;
    setState(() => _loading = true);

    final results = await Future.wait([
      _svc.getPrayerTimes(),
      _svc.getTodayTracker(),
    ]);

    final pt = results[0] as PrayerTimes?;
    final tracker = results[1];

    if (!mounted) return;
    setState(() {
      _pt = pt;
      _tracker = tracker as Map<String, bool>;
      _loading = false;
      if (pt != null) {
        _buildRows(pt, tracker);
        _updateLeft(pt);
        _startTimer(pt);
      }
    });
  }

  void _buildRows(PrayerTimes pt, Map<String, bool> tracker) {
    final fmt = DateFormat('h:mm a');
    final now = DateTime.now();
    final curEnum = pt.currentPrayer();
    final nxtEnum = pt.nextPrayer();

    _rows = [
      _PRow(
        name: 'Fajr',
        arabic: 'الفجر',
        emoji: '🌙',
        color: _C.fajr,
        time: fmt.format(pt.fajr),
        isCurrent: curEnum == Prayer.fajr,
        isNext: nxtEnum == Prayer.fajr,
        isPassed: pt.fajr.isBefore(now),
        doneTodayOverride: tracker['Fajr'] ?? false,
      ),
      _PRow(
        name: 'Sunrise',
        arabic: 'الشروق',
        emoji: '🌅',
        color: _C.dhuhr,
        time: fmt.format(pt.sunrise),
        isPassed: pt.sunrise.isBefore(now),
        isSalah: false,
      ),
      _PRow(
        name: 'Dhuhr',
        arabic: 'الظهر',
        emoji: '☀️',
        color: _C.dhuhr,
        time: fmt.format(pt.dhuhr),
        isCurrent: curEnum == Prayer.dhuhr,
        isNext: nxtEnum == Prayer.dhuhr,
        isPassed: pt.dhuhr.isBefore(now),
        doneTodayOverride: tracker['Dhuhr'] ?? false,
      ),
      _PRow(
        name: 'Asr',
        arabic: 'العصر',
        emoji: '⛅',
        color: _C.asr,
        time: fmt.format(pt.asr),
        isCurrent: curEnum == Prayer.asr,
        isNext: nxtEnum == Prayer.asr,
        isPassed: pt.asr.isBefore(now),
        doneTodayOverride: tracker['Asr'] ?? false,
      ),
      _PRow(
        name: 'Maghrib',
        arabic: 'المغرب',
        emoji: '🌇',
        color: _C.maghrib,
        time: fmt.format(pt.maghrib),
        isCurrent: curEnum == Prayer.maghrib,
        isNext: nxtEnum == Prayer.maghrib,
        isPassed: pt.maghrib.isBefore(now),
        doneTodayOverride: tracker['Maghrib'] ?? false,
      ),
      _PRow(
        name: 'Isha',
        arabic: 'العشاء',
        emoji: '🌃',
        color: _C.isha,
        time: fmt.format(pt.isha),
        isCurrent: curEnum == Prayer.isha,
        isNext: nxtEnum == Prayer.isha,
        isPassed: pt.isha.isBefore(now),
        doneTodayOverride: tracker['Isha'] ?? false,
      ),
    ];
  }

  void _updateLeft(PrayerTimes pt) {
    final t = _svc.getNextPrayerTime(pt);
    if (t != null && mounted) {
      final rem = t.difference(DateTime.now());
      if (!rem.isNegative) setState(() => _timeLeft = rem);
    }
  }

  void _startTimer(PrayerTimes pt) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) {
        _timer?.cancel();
        return;
      }
      final t = _svc.getNextPrayerTime(pt);
      if (t == null) return;
      final rem = t.difference(DateTime.now());
      if (rem.isNegative) {
        _timer?.cancel();
        _fetch();
      } else {
        setState(() => _timeLeft = rem);
      }
    });
  }

  Future<void> _toggle(String name, bool current) async {
    HapticFeedback.lightImpact();
    await _svc.markPrayer(name, !current);
    final updated = await _svc.getTodayTracker();
    if (!mounted) return;
    setState(() {
      _tracker = updated;
      if (_pt != null) _buildRows(_pt!, updated);
    });
  }

  // ── Formatting ────────────────────────────────────────────────────────────
  String _fmtLeft(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours.toString().padLeft(2, '0');
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  int get _doneCount => _tracker.values.where((v) => v).length;
  String get _nextName => _pt != null ? _svc.getNextPrayerName(_pt!) : '---';
  Color get _nextColor =>
      _pt == null ? _C.gold : _pColor(_svc.getNextPrayerEnum(_pt!).name);
  String get _nextEmoji =>
      _pt == null ? '🌙' : _pEmoji(_svc.getNextPrayerEnum(_pt!).name);

  Color _pColor(String n) => switch (n.toLowerCase()) {
        'fajr' => _C.fajr,
        'dhuhr' => _C.dhuhr,
        'asr' => _C.asr,
        'maghrib' => _C.maghrib,
        'isha' => _C.isha,
        _ => _C.gold,
      };
  String _pEmoji(String n) => switch (n.toLowerCase()) {
        'fajr' => '🌙',
        'sunrise' => '🌅',
        'dhuhr' => '☀️',
        'asr' => '⛅',
        'maghrib' => '🌇',
        'isha' => '🌃',
        _ => '🕌',
      };

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Stack(
        children: [
          // Rotating Islamic geo background
          AnimatedBuilder(
            animation: _bgRot,
            builder: (_, __) => CustomPaint(
              painter: _BgPainter(rot: _bgRot.value),
              size: MediaQuery.of(context).size,
            ),
          ),
          // Ambient gold glow at top
          AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) => Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, -.85),
                  radius: .7,
                  colors: [
                    _C.gold.withOpacity(.10 * _pulse.value),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Main content
          if (_loading) _buildLoading() else _buildBody(),
        ],
      ),
    );
  }

  // ── Loading ───────────────────────────────────────────────────────────────
  Widget _buildLoading() => const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation(_C.gold),
              ),
            ),
            SizedBox(height: 16),
            Text(
              'Calculating prayer times…',
              style: TextStyle(
                color: _C.textMut,
                fontSize: 13,
                fontFamily: 'Poppins',
                letterSpacing: .5,
              ),
            ),
          ],
        ),
      );

  // ── Body ──────────────────────────────────────────────────────────────────
  Widget _buildBody() {
    return RefreshIndicator(
      color: _C.gold,
      backgroundColor: _C.bgCard,
      onRefresh: _fetch,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // ─ Next prayer big card
                _buildNextCard(),
                const SizedBox(height: 14),
                // ─ Tracker card
                _buildTrackerCard(),
                const SizedBox(height: 22),
                // ─ Section label
                _label('Prayer Times'),
                const SizedBox(height: 12),
                // ─ Individual prayer rows
                ..._rows.asMap().entries.map((e) => _buildRow(e.value, e.key)),
                const SizedBox(height: 80),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // ── SliverAppBar ──────────────────────────────────────────────────────────
  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 175,
      pinned: true,
      floating: false,
      backgroundColor: _C.bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      automaticallyImplyLeading: false,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
      ),
      title: _collapsedTitle(),
      actions: [
        GestureDetector(
          onTap: _fetch,
          child: Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(.07),
              border: Border.all(color: Colors.white.withOpacity(.12)),
            ),
            child: const Icon(
              Icons.refresh_rounded,
              color: _C.textSec,
              size: 18,
            ),
          ),
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.parallax,
        background: _buildHeaderBg(),
      ),
    );
  }

  Widget _collapsedTitle() => Row(
        children: [
          const Text('🕌', style: TextStyle(fontSize: 18)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'مَوَاقِيتُ الصَّلَاة',
                style: TextStyle(
                  color: _C.gold,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  fontFamily: 'Amiri',
                ),
              ),
              Text(
                DateFormat('').format(DateTime.now()),
                style: const TextStyle(
                  color: _C.textMut,
                  fontSize: 10,
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
        ],
      );

  Widget _buildHeaderBg() {
    return AnimatedBuilder(
      animation: Listenable.merge([_shimCtrl, _pulseCtrl]),
      builder: (_, __) => Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0C0907), Color(0xFF080808)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      '',
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        color: _C.gold,
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                    // Gold shimmer location pill
                    AnimatedBuilder(
                      animation: _shimCtrl,
                      builder: (_, __) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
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
                              _C.goldDk,
                            ],
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.location_on_rounded,
                              size: 11,
                              color: Color(0xFF080808),
                            ),
                            SizedBox(width: 4),
                            Text(
                              'GPS Location',
                              style: TextStyle(
                                color: Color(0xFF080808),
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Prayer Times',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -.5,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  DateFormat('EEEE, dd MMMM yyyy').format(DateTime.now()),
                  style: const TextStyle(
                    color: _C.textSec,
                    fontSize: 12,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // NEXT PRAYER CARD — live countdown ring + 5-dot progress
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildNextCard() {
    final nc = _nextColor;
    final ne = _nextEmoji;
    final nt = _pt != null
        ? DateFormat(
            'h:mm a',
          ).format(_svc.getNextPrayerTime(_pt!) ?? DateTime.now())
        : '--:--';
    final nxtEnum = _pt?.nextPrayer();

    return AnimatedBuilder(
      animation: Listenable.merge([_pulseCtrl, _shimCtrl, _floatCtrl]),
      builder: (_, __) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: const Alignment(-1, -1),
            end: const Alignment(1, 1),
            colors: [nc.withOpacity(.22), _C.bgCard, nc.withOpacity(.07)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: nc.withOpacity(.40), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: nc.withOpacity(.28 * _pulse.value),
              blurRadius: 40,
              offset: const Offset(0, 10),
            ),
            const BoxShadow(
              color: Colors.black,
              blurRadius: 20,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                // 3D floating icon
                Transform.translate(
                  offset: Offset(0, _float.value * .4),
                  child: _icon3d(ne, nc, 64),
                ),
                const SizedBox(width: 16),
                // Name + time
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'NEXT PRAYER',
                            style: TextStyle(
                              color: nc.withOpacity(.8),
                              fontSize: 9,
                              letterSpacing: 2.5,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(width: 8),
                          _liveBadge(nc),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _nextName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -.5,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        nt,
                        style: const TextStyle(
                          color: _C.textSec,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ),
                // Countdown ring
                _countdownRing(nc),
              ],
            ),
            const SizedBox(height: 18),
            // Shimmer divider
            _shimDivider(nc),
            const SizedBox(height: 16),
            // 5-dot mini progress row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: PrayerService.salahNames.map((name) {
                final done = _tracker[name] ?? false;
                final isNext =
                    name.toLowerCase() == (nxtEnum?.name.toLowerCase() ?? '');
                final col = _pColor(name.toLowerCase());
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: isNext ? 36 : 28,
                      height: isNext ? 36 : 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: done ? col : Colors.transparent,
                        border: Border.all(
                          color: done
                              ? col
                              : isNext
                                  ? col.withOpacity(.8)
                                  : _C.border,
                          width: isNext ? 2.0 : 1.5,
                        ),
                        boxShadow: done
                            ? [
                                BoxShadow(
                                  color: col.withOpacity(.4),
                                  blurRadius: 10,
                                ),
                              ]
                            : [],
                      ),
                      child: done
                          ? const Icon(
                              Icons.check_rounded,
                              color: Colors.white,
                              size: 14,
                            )
                          : isNext
                              ? Center(
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: col,
                                    ),
                                  ),
                                )
                              : null,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      name.substring(0, 3),
                      style: TextStyle(
                        color: done
                            ? col
                            : isNext
                                ? _C.textSec
                                : _C.textMut,
                        fontSize: 8,
                        letterSpacing: .5,
                        fontFamily: 'Poppins',
                        fontWeight: done ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _liveBadge(Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: c.withOpacity(.15),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: c.withOpacity(.35)),
        ),
        child: Text(
          'LIVE',
          style: TextStyle(
            color: c,
            fontSize: 7,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w800,
            fontFamily: 'Poppins',
          ),
        ),
      );

  Widget _countdownRing(Color c) {
    final totalSec = const Duration(hours: 6).inSeconds.toDouble();
    final remaining = _timeLeft.inSeconds.toDouble();
    final progress = (remaining / totalSec).clamp(.0, 1.0);

    return AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) => SizedBox(
        width: 82,
        height: 82,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(82, 82),
              painter: _RingPainter(
                progress: progress,
                color: c,
                pulse: _pulse.value,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _fmtLeft(_timeLeft).substring(0, 5),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    fontFamily: 'Poppins',
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const Text(
                  'left',
                  style: TextStyle(
                    color: _C.textMut,
                    fontSize: 8,
                    letterSpacing: 1,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // TRACKER CARD — 5 tap-to-toggle buttons + animated progress bar
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildTrackerCard() {
    final done = _doneCount;
    final pct = done / 5.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _C.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _C.bdrGold),
        boxShadow: const [
          BoxShadow(color: Colors.black, blurRadius: 14, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header row ──────────────────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _miniCircle('📿'),
                  const SizedBox(width: 10),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's Prayers",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Text(
                        'Tap to mark as read',
                        style: TextStyle(
                          color: _C.textMut,
                          fontSize: 10,
                          fontFamily: 'Poppins',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Big count badge
              AnimatedBuilder(
                animation: _pulseCtrl,
                builder: (_, __) => AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: done == 5
                        ? const LinearGradient(
                            colors: [_C.goldDk, _C.gold, _C.goldLt],
                          )
                        : null,
                    color: done == 5 ? null : _C.bgCardUp,
                    border: Border.all(
                      color: done == 5 ? _C.gold : _C.border,
                      width: 1.5,
                    ),
                    boxShadow: done == 5
                        ? [
                            BoxShadow(
                              color: _C.gold.withOpacity(.4 * _pulse.value),
                              blurRadius: 22,
                            ),
                          ]
                        : [],
                  ),
                  child: Center(
                    child: Text(
                      '$done/5',
                      style: TextStyle(
                        color: done == 5 ? const Color(0xFF080808) : _C.gold,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // ── Animated progress bar ────────────────────────────────────────────
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              children: [
                Container(height: 7, color: _C.border),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  height: 7,
                  width: (MediaQuery.of(context).size.width - 72) * pct,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_C.goldDk, _C.gold, _C.goldLt],
                    ),
                    boxShadow: [
                      BoxShadow(color: _C.gold.withOpacity(.4), blurRadius: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── 5 tap-toggle buttons ─────────────────────────────────────────────
          Row(
            children: PrayerService.salahNames.map((name) {
              final isDone = _tracker[name] ?? false;
              final col = _pColor(name.toLowerCase());
              final emoji = _pEmoji(name.toLowerCase());

              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () => _toggle(name, isDone),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 70,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: isDone
                            ? LinearGradient(
                                begin: const Alignment(-.5, -1),
                                end: const Alignment(.5, 1),
                                colors: [
                                  col.withOpacity(.30),
                                  col.withOpacity(.10),
                                ],
                              )
                            : null,
                        color: isDone ? null : _C.bgCardUp,
                        border: Border.all(
                          color: isDone ? col.withOpacity(.65) : _C.border,
                          width: 1.5,
                        ),
                        boxShadow: isDone
                            ? [
                                BoxShadow(
                                  color: col.withOpacity(.30),
                                  blurRadius: 14,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            : [],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: isDone
                                ? Icon(
                                    Icons.check_circle_rounded,
                                    color: col,
                                    size: 24,
                                    key: const ValueKey('ck'),
                                  )
                                : Text(
                                    emoji,
                                    style: const TextStyle(fontSize: 22),
                                    key: const ValueKey('em'),
                                  ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            name.substring(0, 3),
                            style: TextStyle(
                              color: isDone ? col : _C.textMut,
                              fontSize: 9,
                              letterSpacing: .5,
                              fontFamily: 'Poppins',
                              fontWeight:
                                  isDone ? FontWeight.w800 : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          // ── Alhamdulillah banner if all done ────────────────────────────────
          if (done == 5) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1C1608), Color(0xFF252010)],
                ),
                border: Border.all(color: _C.gold.withOpacity(.4)),
              ),
              child: const Column(
                children: [
                  Text(
                    'الحمد لله',
                    style: TextStyle(
                      fontFamily: 'Amiri',
                      fontSize: 22,
                      color: _C.goldLt,
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Mashaa Allah! All 5 prayers completed ✨',
                    style: TextStyle(
                      color: _C.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  // INDIVIDUAL PRAYER ROW
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildRow(_PRow p, int i) {
    final done = p.isSalah ? (p.doneTodayOverride) : false;

    return SlideTransition(
      position: i < _rowSlides.length
          ? _rowSlides[i]
          : const AlwaysStoppedAnimation(Offset.zero),
      child: FadeTransition(
        opacity: i < _rowFades.length
            ? _rowFades[i]
            : const AlwaysStoppedAnimation(1.0),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => GestureDetector(
              onTap: p.isSalah ? () => _toggle(p.name, done) : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  gradient: p.isCurrent
                      ? LinearGradient(
                          begin: const Alignment(-1, -.5),
                          end: const Alignment(1, .5),
                          colors: [
                            p.color.withOpacity(.22),
                            _C.bgCard,
                            p.color.withOpacity(.06),
                          ],
                        )
                      : done
                          ? LinearGradient(
                              begin: const Alignment(-1, -.5),
                              end: const Alignment(1, .5),
                              colors: [p.color.withOpacity(.10), _C.bgCard],
                            )
                          : null,
                  color: (p.isCurrent || done) ? null : _C.bgCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: p.isCurrent
                        ? p.color.withOpacity(.55)
                        : done
                            ? p.color.withOpacity(.35)
                            : _C.border,
                    width: p.isCurrent ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    if (p.isCurrent)
                      BoxShadow(
                        color: p.color.withOpacity(.22 * _pulse.value),
                        blurRadius: 26,
                        offset: const Offset(0, 6),
                      ),
                    const BoxShadow(
                      color: Colors.black,
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // ─ 3D icon
                    _icon3d(p.emoji, p.color, 50),
                    const SizedBox(width: 14),
                    // ─ Name + Arabic
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                p.name,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Poppins',
                                  color: p.isPassed && !p.isCurrent
                                      ? _C.textMut
                                      : Colors.white,
                                ),
                              ),
                              if (p.isNext) ...[
                                const SizedBox(width: 8),
                                _badge('NEXT', p.color),
                              ],
                              if (p.isCurrent) ...[
                                const SizedBox(width: 8),
                                _badge('NOW', p.color, solid: true),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            p.arabic,
                            style: TextStyle(
                              fontFamily: 'Amiri',
                              fontSize: 14,
                              height: 1.4,
                              color: p.isPassed
                                  ? _C.textMut
                                  : p.color.withOpacity(.75),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // ─ Time + tick
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          p.time,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Poppins',
                            color: p.isPassed && !p.isCurrent
                                ? _C.textMut
                                : Colors.white,
                          ),
                        ),
                        const SizedBox(height: 7),
                        if (p.isSalah)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: done ? p.color : Colors.transparent,
                              border: Border.all(
                                color: done ? p.color : _C.border,
                                width: 1.5,
                              ),
                              boxShadow: done
                                  ? [
                                      BoxShadow(
                                        color: p.color.withOpacity(.35),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: done
                                ? const Icon(
                                    Icons.check_rounded,
                                    color: Colors.white,
                                    size: 14,
                                  )
                                : const Icon(
                                    Icons.add_rounded,
                                    color: _C.textMut,
                                    size: 14,
                                  ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: _C.bgCardUp,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Info',
                              style: TextStyle(
                                color: _C.textMut,
                                fontSize: 8,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ── Shared small widgets ──────────────────────────────────────────────────
  Widget _label(String text) => Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_C.goldLt, _C.gold],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      );

  Widget _badge(String txt, Color c, {bool solid = false}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: solid ? c : c.withOpacity(.15),
          borderRadius: BorderRadius.circular(4),
          border: solid ? null : Border.all(color: c.withOpacity(.4)),
        ),
        child: Text(
          txt,
          style: TextStyle(
            color: solid ? const Color(0xFF080808) : c,
            fontSize: 7,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w800,
            fontFamily: 'Poppins',
          ),
        ),
      );

  Widget _shimDivider(Color c) => AnimatedBuilder(
        animation: _shimCtrl,
        builder: (_, __) => Container(
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(_shim.value - 1.5, 0),
              end: Alignment(_shim.value + 1.5, 0),
              colors: [
                Colors.transparent,
                c.withOpacity(.5),
                _C.goldLt,
                c.withOpacity(.5),
                Colors.transparent,
              ],
            ),
          ),
        ),
      );

  Widget _miniCircle(String emoji) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF252010), Color(0xFF0F0C06)],
          ),
          border: Border.all(color: _C.gold.withOpacity(.4)),
        ),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 15))),
      );

  /// 3D-looking prayer icon — layered shadows + highlight
  Widget _icon3d(String emoji, Color c, double sz) => Stack(
        alignment: Alignment.center,
        children: [
          // Ambient glow
          Container(
            width: sz + 18,
            height: sz + 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [c.withOpacity(.15), Colors.transparent],
              ),
            ),
          ),
          // 3D shadow offset
          Transform.translate(
            offset: const Offset(2.5, 4),
            child: Container(
              width: sz,
              height: sz,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.withOpacity(.07),
              ),
            ),
          ),
          // Main circle
          Container(
            width: sz,
            height: sz,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: const Alignment(-.7, -.9),
                end: const Alignment(.7, .9),
                colors: [c.withOpacity(.22), _C.bgCard, c.withOpacity(.05)],
              ),
              border: Border.all(color: c.withOpacity(.45), width: 1.2),
              boxShadow: [
                BoxShadow(color: c.withOpacity(.20), blurRadius: 16),
                const BoxShadow(
                  color: Colors.black,
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: Center(
              child: Text(emoji, style: TextStyle(fontSize: sz * .44)),
            ),
          ),
          // Top light highlight
          Positioned(
            top: 10,
            left: sz * .22,
            child: Container(
              width: sz * .3,
              height: sz * .14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  colors: [Colors.white.withOpacity(.15), Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// COUNTDOWN RING PAINTER
// ─────────────────────────────────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  final double progress, pulse;
  final Color color;
  const _RingPainter({
    required this.progress,
    required this.color,
    required this.pulse,
  });

  @override
  void paint(Canvas canvas, Size sz) {
    final cx = sz.width / 2, cy = sz.height / 2;
    final r = sz.width * .44;
    const start = -math.pi / 2;

    // Track
    canvas.drawCircle(
      Offset(cx, cy),
      r,
      Paint()
        ..color = const Color(0xFF242424)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round,
    );

    if (progress > .01) {
      // Glow
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        start,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = color.withOpacity(.25 * pulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
      );
      // Progress arc — sweep gradient
      canvas.drawArc(
        Rect.fromCircle(center: Offset(cx, cy), radius: r),
        start,
        2 * math.pi * progress,
        false,
        Paint()
          ..shader = SweepGradient(
            colors: [color.withOpacity(.5), color, const Color(0xFFECC96A)],
            startAngle: start,
            endAngle: start + 2 * math.pi,
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round,
      );
      // End dot
      final ea = start + 2 * math.pi * progress;
      canvas.drawCircle(
        Offset(cx + r * math.cos(ea), cy + r * math.sin(ea)),
        5.5,
        Paint()
          ..color = const Color(0xFFECC96A)
          ..style = PaintingStyle.fill,
      );
      canvas.drawCircle(
        Offset(cx + r * math.cos(ea), cy + r * math.sin(ea)),
        5.5,
        Paint()
          ..color = const Color(0xFFECC96A).withOpacity(.5 * pulse)
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) =>
      o.progress != progress || o.pulse != pulse;
}

// ─────────────────────────────────────────────────────────────────────────────
// ISLAMIC GEOMETRIC BACKGROUND PAINTER
// ─────────────────────────────────────────────────────────────────────────────
class _BgPainter extends CustomPainter {
  final double rot;
  const _BgPainter({required this.rot});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFD4A843).withOpacity(.028)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6;

    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rot * .006);
    canvas.translate(-size.width / 2, -size.height / 2);

    const cell = 68.0;
    for (int r = -1; r < (size.height / cell).ceil() + 2; r++) {
      for (int c = -1; c < (size.width / cell).ceil() + 2; c++) {
        final cx = c * cell + (r.isOdd ? cell / 2 : 0.0);
        _star(canvas, Offset(cx, r * cell), cell * .32, p);
      }
    }
    canvas.restore();
  }

  void _star(Canvas canvas, Offset c, double r, Paint p) {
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
