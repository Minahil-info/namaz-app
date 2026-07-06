import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:hive/hive.dart';
import 'dart:math' as math;

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import '../auth/login_screen.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DATA
// ─────────────────────────────────────────────────────────────────────────────
enum _IconType { prayer, qibla, quran, tasbeeh }

class _Page {
  final String arabic, source, titleTop, titleBot, desc;
  final _IconType icon;
  final Color accent;
  const _Page(
      {required this.arabic,
      required this.source,
      required this.titleTop,
      required this.titleBot,
      required this.desc,
      required this.icon,
      required this.accent});
}

const _pages = [
  _Page(
    arabic: 'حَافِظُوا عَلَى الصَّلَوَاتِ',
    source: 'Al-Baqarah 2:238',
    titleTop: 'Never Miss',
    titleBot: 'A Prayer',
    desc:
        'GPS-accurate prayer times, Adhan reminders, and streak tracking — all in one elegant place.',
    icon: _IconType.prayer,
    accent: AppColors.fajr,
  ),
  _Page(
    arabic: 'فَوَلِّ وَجْهَكَ شَطْرَ الْمَسْجِدِ الْحَرَامِ',
    source: 'Al-Baqarah 2:144',
    titleTop: 'Find Qibla',
    titleBot: 'Anywhere',
    desc:
        'Pinpoint Qibla direction using your compass — offline, instant, and perfectly accurate.',
    icon: _IconType.qibla,
    accent: AppColors.dhuhr,
  ),
  _Page(
    arabic: 'اقْرَأْ بِاسْمِ رَبِّكَ الَّذِي خَلَقَ',
    source: 'Al-Alaq 96:1',
    titleTop: 'Explore',
    titleBot: 'The Quran',
    desc:
        'All 114 Surahs with Urdu & English translation, authentic Tafsir, and a daily Ayah.',
    icon: _IconType.quran,
    accent: AppColors.asr,
  ),
  _Page(
    arabic: 'وَاذْكُر رَّبَّكَ كَثِيرًا',
    source: 'Aal-Imran 3:41',
    titleTop: 'Track Your',
    titleBot: 'Ibadah',
    desc:
        'Digital Tasbeeh, 99 Names of Allah, Hadith collection, and spiritual progress badges.',
    icon: _IconType.tasbeeh,
    accent: AppColors.isha,
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// SCREEN
// ─────────────────────────────────────────────────────────────────────────────
class OnboardingScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const OnboardingScreen({super.key, required this.onComplete});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _ctrl = PageController();
  int _cur = 0;
  bool _busy = false;

  // Per-page stagger
  late final List<AnimationController> _pageCtrs;
  late final List<Animation<double>> _iconScale;
  late final List<Animation<double>> _fade;
  late final List<Animation<Offset>> _slide;

  // Ambient
  late final AnimationController _floatCtrl;
  late final Animation<double> _float;
  late final AnimationController _bgCtrl;
  late final Animation<double> _bgRot;
  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light));

    _pageCtrs = List.generate(
        _pages.length,
        (_) => AnimationController(
            vsync: this, duration: const Duration(milliseconds: 750)));

    _iconScale = _pageCtrs
        .map((c) => Tween<double>(begin: 0.3, end: 1.0).animate(CurvedAnimation(
            parent: c,
            curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack))))
        .toList();
    _fade = _pageCtrs
        .map((c) => Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
            parent: c, curve: const Interval(0.3, 1.0, curve: Curves.easeIn))))
        .toList();
    _slide = _pageCtrs
        .map((c) => Tween<Offset>(
                begin: const Offset(0, 0.28), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: c,
                curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic))))
        .toList();

    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000))
      ..repeat(reverse: true);
    _float = Tween<double>(begin: -12.0, end: 12.0)
        .animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 80))
          ..repeat();
    _bgRot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgCtrl);

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    WidgetsBinding.instance.addPostFrameCallback((_) => _animate(0));
  }

  void _animate(int i) => _pageCtrs[i].forward(from: 0);

  void _onPage(int i) {
    setState(() => _cur = i);
    _animate(i);
  }

  void _next() {
    if (_cur < _pages.length - 1) {
      _ctrl.nextPage(
          duration: const Duration(milliseconds: 550),
          curve: Curves.easeInOutCubic);
    } else {
      _complete();
    }
  }

  Future<void> _complete() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final b = await Hive.openBox('settings');
      await b.put('onboarding_complete', true);
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => const LoginScreen(),
      transitionsBuilder: (_, a, __, c) => FadeTransition(opacity: a, child: c),
      transitionDuration: const Duration(milliseconds: 500),
    ));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _floatCtrl.dispose();
    _bgCtrl.dispose();
    _glowCtrl.dispose();
    for (final c in _pageCtrs) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final pg = _pages[_cur];
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: Stack(children: [
        // Rotating geometric bg
        AnimatedBuilder(
          animation: _bgRot,
          builder: (_, __) => CustomPaint(
            painter: _GeoBgPainter(rot: _bgRot.value, accent: pg.accent),
            size: size,
          ),
        ),
        // Per-page accent glow
        AnimatedContainer(
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -0.3),
              radius: 0.85,
              colors: [pg.accent.withOpacity(0.13), Colors.transparent],
            ),
          ),
        ),
        // Pages
        PageView.builder(
          controller: _ctrl,
          itemCount: _pages.length,
          onPageChanged: _onPage,
          itemBuilder: (_, i) => _buildPage(i, size),
        ),
        // Skip button
        if (_cur < _pages.length - 1)
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 22,
            child: _buildSkip(),
          ),
        // Bottom bar
        Positioned(bottom: 0, left: 0, right: 0, child: _buildBar()),
      ]),
    );
  }

  Widget _buildPage(int i, Size size) {
    final pg = _pages[i];
    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(children: [
        SizedBox(height: MediaQuery.of(context).padding.top + 72),
        // 3D Icon
        ScaleTransition(
          scale: _iconScale[i],
          child: AnimatedBuilder(
            animation: Listenable.merge([_floatCtrl, _glowCtrl]),
            builder: (_, __) => Transform.translate(
              offset: i == _cur ? Offset(0, _float.value) : Offset.zero,
              child: _build3DIcon(pg.icon, pg.accent),
            ),
          ),
        ),
        const SizedBox(height: 38),
        // Text content
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: SlideTransition(
            position: _slide[i],
            child: FadeTransition(opacity: _fade[i], child: _buildContent(pg)),
          ),
        ),
        const SizedBox(height: 170),
      ]),
    );
  }

  Widget _build3DIcon(_IconType type, Color accent) {
    return SizedBox(
      width: 200,
      height: 200,
      child: Stack(alignment: Alignment.center, children: [
        // Wide ambient glow
        AnimatedBuilder(
          animation: _glow,
          builder: (_, __) => Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(colors: [
                accent.withOpacity(0.18 * _glow.value),
                Colors.transparent,
              ]),
            ),
          ),
        ),
        // 3D shadow offset
        Transform.translate(
          offset: const Offset(6, 9),
          child: Container(
            width: 155,
            height: 155,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: accent.withOpacity(0.06)),
          ),
        ),
        // Outer ring
        Container(
          width: 162,
          height: 162,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: accent.withOpacity(0.2), width: 1),
          ),
        ),
        // Main circle with gradient
        Container(
          width: 155,
          height: 155,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: const Alignment(-0.7, -0.9),
              end: const Alignment(0.7, 0.9),
              colors: [
                accent.withOpacity(0.2),
                const Color(0xFF0D0B06),
                const Color(0xFF080808)
              ],
            ),
            border: Border.all(color: accent.withOpacity(0.5), width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: accent.withOpacity(0.25),
                  blurRadius: 35,
                  spreadRadius: 2),
              const BoxShadow(
                  color: Colors.black, blurRadius: 18, spreadRadius: 2),
            ],
          ),
          child: AnimatedBuilder(
            animation: _glow,
            builder: (_, __) => CustomPaint(
              painter:
                  _Icon3DPainter(type: type, accent: accent, glow: _glow.value),
            ),
          ),
        ),
        // Top highlight
        Positioned(
          top: 24,
          left: 44,
          child: Container(
            width: 54,
            height: 18,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.14), Colors.transparent]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildContent(_Page pg) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Arabic verse
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.gold.withOpacity(0.06),
          border: Border.all(color: AppColors.gold.withOpacity(0.2), width: 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(pg.arabic,
              textAlign: TextAlign.right,
              style: TextStyles.arabic.copyWith(
                  fontSize: 21, color: AppColors.goldLight, height: 1.9)),
          const SizedBox(height: 5),
          Text(pg.source,
              style: TextStyles.bodySmall.copyWith(
                  color: AppColors.gold.withOpacity(0.5),
                  letterSpacing: 0.5,
                  fontSize: 11)),
        ]),
      ),
      const SizedBox(height: 26),
      // Title
      RichText(
          text: TextSpan(children: [
        TextSpan(
            text: '${pg.titleTop}\n',
            style: TextStyles.h1.copyWith(
                fontSize: 38,
                color: Colors.white,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: -0.5)),
        TextSpan(
            text: pg.titleBot,
            style: TextStyles.h1.copyWith(
                fontSize: 38,
                color: AppColors.gold,
                fontWeight: FontWeight.w200,
                height: 1.15,
                letterSpacing: -0.5)),
      ])),
      const SizedBox(height: 16),
      Container(
        width: 32,
        height: 2,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [AppColors.gold, AppColors.goldLight]),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
      const SizedBox(height: 14),
      Text(pg.desc,
          style: TextStyles.bodyMediumDark.copyWith(
              color: AppColors.darkTextSecondary, height: 1.75, fontSize: 14)),
    ]);
  }

  Widget _buildSkip() {
    return GestureDetector(
      onTap: _complete,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Text('Skip',
            style: TextStyles.bodySmall.copyWith(
                color: AppColors.darkTextMuted,
                letterSpacing: 1.5,
                fontSize: 11)),
      ),
    );
  }

  Widget _buildBar() {
    final isLast = _cur == _pages.length - 1;
    return Container(
      padding: EdgeInsets.fromLTRB(
          24, 20, 24, MediaQuery.of(context).padding.bottom + 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            const Color(0xFF080808).withOpacity(0.98)
          ],
        ),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SmoothPageIndicator(
          controller: _ctrl,
          count: _pages.length,
          effect: WormEffect(
            dotHeight: 6,
            dotWidth: 6,
            spacing: 9,
            activeDotColor: AppColors.gold,
            dotColor: Colors.white.withOpacity(0.14),
            type: WormType.thin,
          ),
        ),
        const SizedBox(height: 24),
        Row(children: [
          if (!isLast) ...[
            Expanded(child: _outlineBtn('Skip', _complete)),
            const SizedBox(width: 14),
          ],
          Expanded(
              child: _primaryBtn(
                  isLast ? '🕌  Begin Journey' : 'Continue', _next)),
        ]),
      ]),
    );
  }

  Widget _outlineBtn(String lbl, VoidCallback fn) => GestureDetector(
        onTap: fn,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            color: Colors.white.withOpacity(0.04),
          ),
          child: Center(
              child: Text(lbl,
                  style: TextStyles.buttonMedium
                      .copyWith(color: AppColors.darkTextMuted))),
        ),
      );

  Widget _primaryBtn(String lbl, VoidCallback fn) => GestureDetector(
        onTap: _busy ? null : fn,
        child: AnimatedBuilder(
          animation: _glowCtrl,
          builder: (_, __) => Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(colors: [
                AppColors.goldDark,
                AppColors.gold.withOpacity(0.8 + 0.2 * _glow.value),
                AppColors.goldLight,
                AppColors.gold,
              ]),
              boxShadow: [
                BoxShadow(
                    color: AppColors.gold.withOpacity(0.4 * _glow.value),
                    blurRadius: 24,
                    offset: const Offset(0, 6)),
              ],
            ),
            child: Center(
              child: _busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.0, color: Color(0xFF080808)))
                  : Text(lbl,
                      style: TextStyles.buttonMedium.copyWith(
                          color: const Color(0xFF080808),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5)),
            ),
          ),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// 3D ICON PAINTER — prayer / qibla / quran / tasbeeh
// ─────────────────────────────────────────────────────────────────────────────
class _Icon3DPainter extends CustomPainter {
  final _IconType type;
  final Color accent;
  final double glow;
  const _Icon3DPainter(
      {required this.type, required this.accent, required this.glow});

  Paint get _stroke => Paint()
    ..color = accent.withOpacity(0.95)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2.2
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  Paint get _fill => Paint()
    ..color = accent.withOpacity(0.13)
    ..style = PaintingStyle.fill;
  Paint get _glowPaint => Paint()
    ..color = accent.withOpacity(0.35 * glow)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 4.5
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

  void drawStar(Canvas canvas, Offset c, double r, {int points = 5}) {
    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final a = (i * math.pi / points) - math.pi / 2;
      final rad = i.isEven ? r : r * 0.42;
      i == 0
          ? path.moveTo(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a))
          : path.lineTo(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
    }
    path.close();
    canvas.drawPath(path, _fill);
    canvas.drawPath(path, _glowPaint..strokeWidth = 3);
    canvas.drawPath(path, _stroke..strokeWidth = 1.5);
  }

  @override
  void paint(Canvas canvas, Size sz) {
    final cx = sz.width / 2, cy = sz.height / 2;
    switch (type) {
      case _IconType.prayer:
        _prayer(canvas, sz, cx, cy);
        break;
      case _IconType.qibla:
        _qibla(canvas, sz, cx, cy);
        break;
      case _IconType.quran:
        _quran(canvas, sz, cx, cy);
        break;
      case _IconType.tasbeeh:
        _tasbeeh(canvas, sz, cx, cy);
        break;
    }
  }

  void _prayer(Canvas canvas, Size sz, double cx, double cy) {
    // Clock face
    final r = sz.width * 0.29;
    canvas.drawCircle(Offset(cx, cy - sz.height * 0.05), r, _fill);
    canvas.drawCircle(Offset(cx, cy - sz.height * 0.05), r, _glowPaint);
    canvas.drawCircle(
        Offset(cx, cy - sz.height * 0.05), r, _stroke..strokeWidth = 2.2);
    // Hour ticks
    for (int i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final isMain = i % 3 == 0;
      final ctr = Offset(cx, cy - sz.height * 0.05);
      canvas.drawLine(
        Offset(ctr.dx + (r * (isMain ? 0.72 : 0.8)) * math.sin(a),
            ctr.dy - (r * (isMain ? 0.72 : 0.8)) * math.cos(a)),
        Offset(
            ctr.dx + r * 0.88 * math.sin(a), ctr.dy - r * 0.88 * math.cos(a)),
        _stroke..strokeWidth = isMain ? 2.5 : 1.0,
      );
    }
    // Hands
    const hA = -math.pi / 4;
    const mA = math.pi / 3;
    final ctr = Offset(cx, cy - sz.height * 0.05);
    canvas.drawLine(
        ctr,
        Offset(
            ctr.dx + r * 0.55 * math.sin(hA), ctr.dy - r * 0.55 * math.cos(hA)),
        _glowPaint..strokeWidth = 5);
    canvas.drawLine(
        ctr,
        Offset(
            ctr.dx + r * 0.55 * math.sin(hA), ctr.dy - r * 0.55 * math.cos(hA)),
        _stroke..strokeWidth = 3.0);
    canvas.drawLine(
        ctr,
        Offset(
            ctr.dx + r * 0.72 * math.sin(mA), ctr.dy - r * 0.72 * math.cos(mA)),
        _glowPaint..strokeWidth = 4);
    canvas.drawLine(
        ctr,
        Offset(
            ctr.dx + r * 0.72 * math.sin(mA), ctr.dy - r * 0.72 * math.cos(mA)),
        _stroke..strokeWidth = 1.8);
    canvas.drawCircle(
        ctr,
        5,
        Paint()
          ..color = accent
          ..style = PaintingStyle.fill);
    // Prayer mat
    final matY = cy + sz.height * 0.3;
    final path = Path()
      ..moveTo(cx - sz.width * 0.28, matY)
      ..quadraticBezierTo(cx - sz.width * 0.08, matY - sz.height * 0.08, cx,
          matY - sz.height * 0.12)
      ..quadraticBezierTo(cx + sz.width * 0.08, matY - sz.height * 0.08,
          cx + sz.width * 0.28, matY);
    canvas.drawPath(path, _glowPaint..strokeWidth = 3);
    canvas.drawPath(path, _stroke..strokeWidth = 2.0);
  }

  void _qibla(Canvas canvas, Size sz, double cx, double cy) {
    final r = sz.width * 0.33;
    canvas.drawCircle(Offset(cx, cy), r, _fill);
    canvas.drawCircle(Offset(cx, cy), r, _glowPaint..strokeWidth = 4);
    canvas.drawCircle(Offset(cx, cy), r, _stroke..strokeWidth = 2.2);
    canvas.drawCircle(
        Offset(cx, cy),
        r * 0.5,
        Paint()
          ..color = accent.withOpacity(0.06)
          ..style = PaintingStyle.fill);
    canvas.drawCircle(
        Offset(cx, cy),
        r * 0.5,
        _stroke
          ..strokeWidth = 0.8
          ..color = accent.withOpacity(0.25));
    // Cardinal ticks
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final isCard = i % 2 == 0;
      canvas.drawLine(
        Offset(cx + r * (isCard ? 0.68 : 0.76) * math.sin(a),
            cy - r * (isCard ? 0.68 : 0.76) * math.cos(a)),
        Offset(cx + r * 0.88 * math.sin(a), cy - r * 0.88 * math.cos(a)),
        _stroke
          ..strokeWidth = isCard ? 2.5 : 1.2
          ..color = accent.withOpacity(i == 0 ? 1 : 0.45),
      );
    }
    // Gold needle (north)
    final np = Path()
      ..moveTo(cx, cy - r * 0.64)
      ..lineTo(cx - 7, cy + 2)
      ..lineTo(cx, cy + r * 0.28)
      ..lineTo(cx + 7, cy + 2)
      ..close();
    canvas.drawPath(
        np,
        Paint()
          ..color = accent
          ..style = PaintingStyle.fill);
    canvas.drawPath(np, _glowPaint..strokeWidth = 3);
    canvas.drawPath(np, _stroke..strokeWidth = 1.5);
    // South needle
    final sp = Path()
      ..moveTo(cx, cy + r * 0.64)
      ..lineTo(cx - 6, cy - 2)
      ..lineTo(cx, cy - r * 0.28)
      ..lineTo(cx + 6, cy - 2)
      ..close();
    canvas.drawPath(
        sp,
        Paint()
          ..color = Colors.white.withOpacity(0.1)
          ..style = PaintingStyle.fill);
    canvas.drawPath(
        sp,
        _stroke
          ..strokeWidth = 1.0
          ..color = accent.withOpacity(0.25));
    canvas.drawCircle(
        Offset(cx, cy),
        5.5,
        Paint()
          ..color = accent
          ..style = PaintingStyle.fill);
    canvas.drawCircle(Offset(cx, cy), 5.5, _glowPaint..strokeWidth = 3);
  }

  void _quran(Canvas canvas, Size sz, double cx, double cy) {
    final bW = sz.width * 0.44, bH = sz.height * 0.54;
    final l = cx - bW / 2, t = cy - bH / 2;
    // Shadow
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(l + 7, t + 7, bW, bH), const Radius.circular(5)),
        Paint()
          ..color = Colors.black.withOpacity(0.25)
          ..style = PaintingStyle.fill);
    // Book
    final rr = RRect.fromRectAndRadius(
        Rect.fromLTWH(l, t, bW, bH), const Radius.circular(5));
    canvas.drawRRect(rr, _fill);
    canvas.drawRRect(rr, _glowPaint..strokeWidth = 4);
    canvas.drawRRect(rr, _stroke..strokeWidth = 2.0);
    // Spine
    canvas.drawLine(
        Offset(l + bW * 0.09, t + 5),
        Offset(l + bW * 0.09, t + bH - 5),
        _stroke
          ..strokeWidth = 3.5
          ..color = accent.withOpacity(0.55));
    // Page lines
    for (int i = 0; i < 8; i++) {
      final lY = t + bH * 0.14 + i * bH * 0.1;
      final lW =
          (i == 3 || i == 6) ? bW * 0.38 : (i == 0 ? bW * 0.55 : bW * 0.7);
      canvas.drawLine(
        Offset(l + bW * 0.16, lY),
        Offset(l + bW * 0.16 + lW, lY),
        _stroke
          ..strokeWidth = (i == 0 ? 1.8 : 1.0)
          ..color = accent.withOpacity(i == 0 ? 0.8 : 0.28),
      );
    }
    // Gold bookmark
    final bm = Path()
      ..moveTo(l + bW * 0.74, t)
      ..lineTo(l + bW * 0.88, t)
      ..lineTo(l + bW * 0.88, t + bH * 0.26)
      ..lineTo(l + bW * 0.81, t + bH * 0.2)
      ..lineTo(l + bW * 0.74, t + bH * 0.26)
      ..close();
    canvas.drawPath(
        bm,
        Paint()
          ..color = accent
          ..style = PaintingStyle.fill);
    canvas.drawPath(bm, _glowPaint..strokeWidth = 2);
    // Star on cover
    drawStar(canvas, Offset(l + bW * 0.5, t + bH * 0.72), bW * 0.09);
  }

  void _tasbeeh(Canvas canvas, Size sz, double cx, double cy) {
    const n = 13;
    final ringR = sz.width * 0.3;
    // Thread first
    for (int i = 0; i < n; i++) {
      final a1 = (i / n) * 2 * math.pi - math.pi / 2;
      final a2 = ((i + 1) / n) * 2 * math.pi - math.pi / 2;
      canvas.drawLine(
        Offset(cx + ringR * math.cos(a1), cy + ringR * math.sin(a1)),
        Offset(cx + ringR * math.cos(a2), cy + ringR * math.sin(a2)),
        _stroke
          ..strokeWidth = 1.2
          ..color = accent.withOpacity(0.2),
      );
    }
    // Beads
    for (int i = 0; i < n; i++) {
      final a = (i / n) * 2 * math.pi - math.pi / 2;
      final bx = cx + ringR * math.cos(a);
      final by = cy + ringR * math.sin(a);
      final br = i == 0 ? 8.5 : 6.0;
      canvas.drawCircle(
          Offset(bx + 2.5, by + 3),
          br,
          Paint()
            ..color = Colors.black.withOpacity(0.2)
            ..style = PaintingStyle.fill);
      canvas.drawCircle(
          Offset(bx, by),
          br,
          Paint()
            ..color = (i == 0 ? accent : accent.withOpacity(0.22))
            ..style = PaintingStyle.fill);
      if (i == 0) {
        canvas.drawCircle(Offset(bx, by), br, _glowPaint..strokeWidth = 4);
      }
      canvas.drawCircle(
          Offset(bx, by), br, _stroke..strokeWidth = i == 0 ? 2.0 : 1.2);
      canvas.drawCircle(
          Offset(bx - br * 0.3, by - br * 0.3),
          br * 0.25,
          Paint()
            ..color = Colors.white.withOpacity(0.28)
            ..style = PaintingStyle.fill);
    }
    // Center
    canvas.drawCircle(Offset(cx, cy), sz.width * 0.11, _fill);
    canvas.drawCircle(
        Offset(cx, cy), sz.width * 0.11, _glowPaint..strokeWidth = 3);
    canvas.drawCircle(
        Offset(cx, cy), sz.width * 0.11, _stroke..strokeWidth = 1.8);
    drawStar(canvas, Offset(cx, cy), sz.width * 0.062);
  }

  @override
  bool shouldRepaint(_Icon3DPainter o) => o.glow != glow || o.accent != accent;
}

class _GeoBgPainter extends CustomPainter {
  final double rot;
  final Color accent;
  const _GeoBgPainter({required this.rot, required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accent.withOpacity(0.042)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rot * 0.012);
    canvas.translate(-size.width / 2, -size.height / 2);
    const cell = 68.0;
    for (int r = -1; r < (size.height / cell).ceil() + 2; r++) {
      for (int c = -1; c < (size.width / cell).ceil() + 2; c++) {
        final cx = c * cell + (r.isOdd ? cell / 2 : 0);
        final cy = r * cell;
        _star8(canvas, Offset(cx, cy), cell * 0.34, paint);
      }
    }
    canvas.restore();
  }

  void _star8(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final a = (i * math.pi / 8) - math.pi / 2;
      final rad = i.isEven ? r : r * 0.42;
      i == 0
          ? path.moveTo(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a))
          : path.lineTo(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_GeoBgPainter o) => o.rot != rot || o.accent != accent;
}
