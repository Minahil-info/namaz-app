import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';
import 'dart:math' as math;

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import '../onboarding/onboarding_screen.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoCtrl;
  late final AnimationController _textCtrl;
  late final AnimationController _pulseCtrl;
  late final AnimationController _floatCtrl;
  late final AnimationController _rotCtrl;
  late final AnimationController _particleCtrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _pulse;
  late final Animation<double> _float;
  late final Animation<double> _rot;
  late final Animation<double> _particleAnim;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF080808),
    ));
    _initAnimations();
    _runSequence();
  }

  void _initAnimations() {
    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200));
    _logoScale = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut));
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
        parent: _logoCtrl,
        curve: const Interval(0.0, 0.35, curve: Curves.easeIn)));

    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _textFade = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _textCtrl, curve: Curves.easeIn));
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutQuint));

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3200))
      ..repeat(reverse: true);
    _float = Tween<double>(begin: -10.0, end: 10.0)
        .animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _rotCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 20))
          ..repeat();
    _rot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_rotCtrl);

    _particleCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat();
    _particleAnim = Tween<double>(begin: 0.0, end: 1.0).animate(_particleCtrl);
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 250));
    _logoCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 700));
    _textCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 1800));
    await _decideNavigation();
  }

  Future<void> _decideNavigation() async {
    if (!mounted) return;
    try {
      final box = await Hive.openBox('settings');
      final bool done =
          box.get('onboarding_complete', defaultValue: false) as bool;
      if (!mounted) return;
      if (!done) {
        _goTo(OnboardingScreen(onComplete: () {}));
        return;
      }
      final User? user = FirebaseAuth.instance.currentUser;
      _goTo(user != null ? const HomeScreen() : const LoginScreen());
    } catch (e) {
      debugPrint('[Splash] nav error: $e');
      if (mounted) _goTo(OnboardingScreen(onComplete: () {}));
    }
  }

  void _goTo(Widget screen) {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, __, ___) => screen,
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 600),
    ));
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _pulseCtrl.dispose();
    _floatCtrl.dispose();
    _rotCtrl.dispose();
    _particleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: Stack(fit: StackFit.expand, children: [
        // Gold rising particles
        AnimatedBuilder(
          animation: _particleAnim,
          builder: (_, __) => CustomPaint(
            painter: _ParticlePainter(t: _particleAnim.value),
            size: size,
          ),
        ),
        // Soft radial glow — breathes with pulse
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.15),
                radius: 1.0,
                colors: [
                  AppColors.gold.withOpacity(0.07 * _pulse.value),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        // Rotating geometric ring (outermost layer)
        AnimatedBuilder(
          animation: _rot,
          builder: (_, __) => Center(
            child: Transform.rotate(
              angle: _rot.value,
              child: CustomPaint(
                painter: const _RingPainter(opacity: 0.06),
                size: Size(size.width * 0.82, size.width * 0.82),
              ),
            ),
          ),
        ),
        // Main content
        SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // 3D Floating Logo
              AnimatedBuilder(
                animation:
                    Listenable.merge([_logoCtrl, _pulseCtrl, _floatCtrl]),
                builder: (_, __) => FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: Transform.translate(
                      offset: Offset(0, _float.value),
                      child: _buildMosqueLogo(size),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 52),
              // App name
              SlideTransition(
                position: _textSlide,
                child:
                    FadeTransition(opacity: _textFade, child: _buildAppName()),
              ),
            ],
          ),
        ),
        // Bottom loading bar
        Positioned(
          bottom: 60,
          left: 0,
          right: 0,
          child: FadeTransition(opacity: _textFade, child: _buildLoader()),
        ),
      ]),
    );
  }

  Widget _buildMosqueLogo(Size size) {
    return SizedBox(
      width: 180,
      height: 180,
      child: Stack(alignment: Alignment.center, children: [
        // Outermost glow halo
        AnimatedBuilder(
          animation: _pulse,
          builder: (_, __) => Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: AppColors.gold.withOpacity(0.4 * _pulse.value),
                    blurRadius: 80,
                    spreadRadius: 20),
                BoxShadow(
                    color: AppColors.gold.withOpacity(0.15 * _pulse.value),
                    blurRadius: 120,
                    spreadRadius: 5),
              ],
            ),
          ),
        ),
        // 3D depth shadow (slightly offset)
        Transform.translate(
          offset: const Offset(6, 9),
          child: Container(
            width: 130,
            height: 130,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.goldDark.withOpacity(0.25),
            ),
          ),
        ),
        // Inner gold ring
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border:
                Border.all(color: AppColors.gold.withOpacity(0.35), width: 1),
          ),
        ),
        // Main logo container
        Container(
          width: 134,
          height: 134,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment(-0.7, -0.9),
              end: Alignment(0.7, 0.9),
              colors: [Color(0xFF252010), Color(0xFF0F0C06), Color(0xFF080808)],
              stops: [0.0, 0.45, 1.0],
            ),
            border:
                Border.all(color: AppColors.gold.withOpacity(0.7), width: 1.5),
          ),
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (_, __) => CustomPaint(
              painter: _SplashMosquePainter(pulse: _pulse.value),
            ),
          ),
        ),
        // Top highlight — 3D light reflection
        Positioned(
          top: 24,
          left: 38,
          child: Container(
            width: 50,
            height: 18,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(colors: [
                Colors.white.withOpacity(0.18),
                Colors.transparent,
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildAppName() {
    return Column(children: [
      Text(
        'بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيْمِ',
        style: TextStyles.arabicSmall
            .copyWith(color: AppColors.gold.withOpacity(0.55), fontSize: 14),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 20),
      ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          colors: [Colors.white, Colors.white],
        ).createShader(bounds),
        child: RichText(
          text: TextSpan(children: [
            TextSpan(
                text: 'Deen',
                style: TextStyles.h1.copyWith(
                    fontSize: 48,
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 4)),
            TextSpan(
                text: 'Connect',
                style: TextStyles.h1.copyWith(
                    fontSize: 48,
                    color: AppColors.gold,
                    fontWeight: FontWeight.w200,
                    letterSpacing: 4)),
          ]),
        ),
      ),
      const SizedBox(height: 18),
      AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (_, __) => Container(
          width: 70,
          height: 1,
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              Colors.transparent,
              AppColors.gold.withOpacity(0.4 + 0.6 * _pulse.value),
              Colors.transparent,
            ]),
          ),
        ),
      ),
      const SizedBox(height: 18),
      Text(
        'Your Spiritual Companion',
        style: TextStyles.bodySmall.copyWith(
            color: AppColors.darkTextMuted, letterSpacing: 3, fontSize: 10),
      ),
    ]);
  }

  Widget _buildLoader() {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 110),
        child: AnimatedBuilder(
          animation: _particleAnim,
          builder: (_, __) => LinearProgressIndicator(
            backgroundColor: AppColors.darkBorder,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.gold),
            minHeight: 1.5,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
      const SizedBox(height: 12),
      Text('Loading blessings...',
          style: TextStyles.bodySmall.copyWith(
              color: AppColors.darkTextMuted, letterSpacing: 2, fontSize: 9)),
    ]);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PAINTERS
// ─────────────────────────────────────────────────────────────────────────────

class _SplashMosquePainter extends CustomPainter {
  final double pulse;
  const _SplashMosquePainter({required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    Paint stroke(double w, double opacity) => Paint()
      ..color = AppColors.gold.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Paint fill(double opacity) => Paint()
      ..color = AppColors.gold.withOpacity(opacity)
      ..style = PaintingStyle.fill;
    Paint glow(double w) => Paint()
      ..color = AppColors.gold.withOpacity(0.3 * pulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    // Crescent moon
    final moonR = size.width * 0.19;
    final moonCenter = Offset(cx, cy - size.height * 0.14);
    canvas.drawCircle(moonCenter, moonR, fill(0.12));
    canvas.drawCircle(moonCenter, moonR, glow(3));
    canvas.drawCircle(moonCenter, moonR, stroke(1.8, 0.9));
    // Crescent cutout
    canvas.drawCircle(
        Offset(moonCenter.dx + moonR * 0.35, moonCenter.dy),
        moonR * 0.76,
        Paint()
          ..color = const Color(0xFF0F0C06)
          ..style = PaintingStyle.fill);

    // Star
    _drawStar(
        canvas,
        Offset(cx + moonR * 0.82, cy - size.height * 0.14 - moonR * 0.1),
        moonR * 0.2,
        stroke(1.0, 0.9),
        fill(0.9),
        glow(2));

    // Main dome
    final domeBottom = Offset(cx, cy + size.height * 0.06);
    final domeW = size.width * 0.36;
    final domeH = size.height * 0.24;
    final domePath = Path()
      ..moveTo(domeBottom.dx - domeW / 2, domeBottom.dy)
      ..cubicTo(
        domeBottom.dx - domeW / 2,
        domeBottom.dy - domeH * 0.4,
        domeBottom.dx - domeW * 0.1,
        domeBottom.dy - domeH,
        domeBottom.dx,
        domeBottom.dy - domeH,
      )
      ..cubicTo(
        domeBottom.dx + domeW * 0.1,
        domeBottom.dy - domeH,
        domeBottom.dx + domeW / 2,
        domeBottom.dy - domeH * 0.4,
        domeBottom.dx + domeW / 2,
        domeBottom.dy,
      )
      ..close();
    canvas.drawPath(domePath, fill(0.12));
    canvas.drawPath(domePath, glow(4));
    canvas.drawPath(domePath, stroke(2.0, 0.9));

    // Left minaret
    _drawMinaret(canvas, Offset(cx - domeW * 0.68, domeBottom.dy), domeH * 0.6,
        stroke(1.5, 0.8), fill(0.1), glow(3));
    // Right minaret
    _drawMinaret(canvas, Offset(cx + domeW * 0.68, domeBottom.dy), domeH * 0.6,
        stroke(1.5, 0.8), fill(0.1), glow(3));

    // Ground line
    canvas.drawLine(
      Offset(cx - domeW * 0.85, domeBottom.dy),
      Offset(cx + domeW * 0.85, domeBottom.dy),
      stroke(1.2, 0.6),
    );
  }

  void _drawStar(Canvas canvas, Offset c, double r, Paint s, Paint f, Paint g) {
    final p = Path();
    for (int i = 0; i < 10; i++) {
      final a = (i * math.pi / 5) - math.pi / 2;
      final rad = i.isEven ? r : r * 0.42;
      final x = c.dx + rad * math.cos(a);
      final y = c.dy + rad * math.sin(a);
      i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
    }
    p.close();
    canvas.drawPath(p, f);
    canvas.drawPath(p, g);
    canvas.drawPath(p, s);
  }

  void _drawMinaret(
      Canvas canvas, Offset base, double h, Paint s, Paint f, Paint g) {
    final w = h * 0.26;
    final p = Path()
      ..moveTo(base.dx - w / 2, base.dy)
      ..lineTo(base.dx - w / 2, base.dy - h * 0.7)
      ..lineTo(base.dx - w * 0.65, base.dy - h * 0.7)
      ..lineTo(base.dx, base.dy - h)
      ..lineTo(base.dx + w * 0.65, base.dy - h * 0.7)
      ..lineTo(base.dx + w / 2, base.dy - h * 0.7)
      ..lineTo(base.dx + w / 2, base.dy)
      ..close();
    canvas.drawPath(p, f);
    canvas.drawPath(p, g);
    canvas.drawPath(p, s);
  }

  @override
  bool shouldRepaint(_SplashMosquePainter o) => o.pulse != pulse;
}

class _ParticlePainter extends CustomPainter {
  final double t;
  const _ParticlePainter({required this.t});

  static final _rng = math.Random(42);
  static final List<List<double>> _pts = List.generate(
      40,
      (_) => [
            _rng.nextDouble(),
            _rng.nextDouble(),
            0.6 + _rng.nextDouble() * 1.6,
            0.02 + _rng.nextDouble() * 0.07,
            _rng.nextDouble(),
          ]);

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in _pts) {
      final y = ((p[1] - t * p[3] + p[4]) % 1.0 + 1.0) % 1.0;
      final fade = math.sin(y * math.pi).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(p[0] * size.width, y * size.height),
        p[2],
        Paint()..color = AppColors.gold.withOpacity(fade * 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter o) => o.t != t;
}

class _RingPainter extends CustomPainter {
  final double opacity;
  const _RingPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..color = AppColors.gold.withOpacity(opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    const n = 16;
    final r = cx * 0.9;
    final path = Path();
    for (int i = 0; i < n; i++) {
      final a = (i / n) * 2 * math.pi;
      final x = cx + r * math.cos(a);
      final y = cy + r * math.sin(a);
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(Offset(cx, cy), r * 0.82, paint..strokeWidth = 0.5);
  }

  @override
  bool shouldRepaint(_) => false;
}
