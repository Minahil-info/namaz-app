import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import 'signup_screen.dart';
import '../home/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _loading = false;
  bool _hidePass = true;
  int _focusedField = -1; // 0=email, 1=pass

  late final AnimationController _entryCtrl;
  late final AnimationController _bgCtrl;
  late final AnimationController _glowCtrl;
  late final AnimationController _iconFloatCtrl;

  late final Animation<double> _entryFade;
  late final Animation<double> _bgRot;
  late final Animation<double> _glow;
  late final Animation<double> _iconFloat;

  // Stagger offsets for form elements
  late final List<Animation<Offset>> _staggerSlides;
  late final List<Animation<double>> _staggerFades;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF080808),
    ));

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1200))
      ..forward();
    _entryFade = CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut));

    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 60))
          ..repeat();
    _bgRot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgCtrl);

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _iconFloatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000))
      ..repeat(reverse: true);
    _iconFloat = Tween<double>(begin: -8.0, end: 8.0).animate(
        CurvedAnimation(parent: _iconFloatCtrl, curve: Curves.easeInOut));

    // 5 stagger items: icon, title, field1, field2, button
    _staggerSlides = List.generate(
        5,
        (i) => Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _entryCtrl,
                curve: Interval(i * 0.08, 0.5 + i * 0.08,
                    curve: Curves.easeOutCubic))));
    _staggerFades = List.generate(
        5,
        (i) => Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
            parent: _entryCtrl,
            curve: Interval(i * 0.08, 0.55 + i * 0.08, curve: Curves.easeIn))));
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _entryCtrl.dispose();
    _bgCtrl.dispose();
    _glowCtrl.dispose();
    _iconFloatCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailCtrl.text.trim(), password: _passCtrl.text.trim());
      if (mounted) {
        _snack('Welcome back! 🕌', AppColors.success);
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()));
      }
    } on FirebaseAuthException catch (e) {
      _snack(_firebaseMsg(e.code), AppColors.error);
    } catch (_) {
      _snack('Something went wrong. Try again.', AppColors.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _forgotPass() async {
    final email = _emailCtrl.text.trim();
    if (email.isEmpty) {
      _snack('Enter your email first.', AppColors.warning);
      return;
    }
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        _snack('Reset email sent! Check your inbox.', AppColors.success);
      }
    } on FirebaseAuthException catch (e) {
      _snack(_firebaseMsg(e.code), AppColors.error);
    }
  }

  String _firebaseMsg(String code) => switch (code) {
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' =>
          'Incorrect email or password.',
        'invalid-email' => 'Invalid email format.',
        'user-disabled' => 'This account has been disabled.',
        'too-many-requests' => 'Too many attempts. Try again later.',
        _ => 'Something went wrong. Try again.',
      };

  void _snack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(msg, style: TextStyles.bodySmall.copyWith(color: Colors.white)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      backgroundColor: const Color(0xFF080808),
      body: Stack(fit: StackFit.expand, children: [
        // Rotating geometric bg
        AnimatedBuilder(
          animation: _bgRot,
          builder: (_, __) => CustomPaint(
            painter: _AuthBgPainter(rot: _bgRot.value),
            size: size,
          ),
        ),
        // Gold glow top
        AnimatedBuilder(
          animation: _glow,
          builder: (_, __) => Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.7),
                radius: 0.7,
                colors: [
                  AppColors.gold.withOpacity(0.08 * _glow.value),
                  Colors.transparent
                ],
              ),
            ),
          ),
        ),
        // Content
        SafeArea(
          child: FadeTransition(
            opacity: _entryFade,
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Form(
                key: _formKey,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      _backBtn(),
                      const SizedBox(height: 32),
                      // 3D Key Icon
                      _staggerItem(0, Center(child: _buildKeyIcon())),
                      const SizedBox(height: 28),
                      // Header text
                      _staggerItem(1, _buildHeader()),
                      const SizedBox(height: 36),
                      // Form card
                      _staggerItem(2, _buildEmail()),
                      const SizedBox(height: 16),
                      _staggerItem(3, _buildPassword()),
                      const SizedBox(height: 6),
                      _buildForgotRow(),
                      const SizedBox(height: 26),
                      _staggerItem(4, _buildSignInBtn()),
                      const SizedBox(height: 32),
                      _buildDivider(),
                      const SizedBox(height: 28),
                      _buildSignUpRow(),
                      const SizedBox(height: 40),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _staggerItem(int i, Widget child) => SlideTransition(
        position: _staggerSlides[i],
        child: FadeTransition(opacity: _staggerFades[i], child: child),
      );

  Widget _backBtn() => GestureDetector(
        onTap: () => Navigator.maybePop(context),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.darkBgCard,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: const Icon(Icons.arrow_back_ios_new_rounded,
              size: 16, color: AppColors.darkTextSecondary),
        ),
      );

  Widget _buildKeyIcon() {
    return AnimatedBuilder(
      animation: Listenable.merge([_iconFloatCtrl, _glowCtrl]),
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _iconFloat.value * 0.6),
        child: SizedBox(
          width: 120,
          height: 120,
          child: Stack(alignment: Alignment.center, children: [
            // Glow
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.gold.withOpacity(0.18 * _glow.value),
                  Colors.transparent,
                ]),
              ),
            ),
            // 3D shadow
            Transform.translate(
              offset: const Offset(4, 6),
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withOpacity(0.06)),
              ),
            ),
            // Main circle
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment(-0.7, -0.9),
                  end: Alignment(0.7, 0.9),
                  colors: [
                    Color(0xFF201A08),
                    Color(0xFF0D0B05),
                    Color(0xFF080808)
                  ],
                ),
                border: Border.all(
                    color: AppColors.gold.withOpacity(0.6), width: 1.5),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.gold.withOpacity(0.25 * _glow.value),
                      blurRadius: 30,
                      spreadRadius: 2),
                  const BoxShadow(color: Colors.black, blurRadius: 12),
                ],
              ),
              child: const Icon(Icons.lock_outline_rounded,
                  color: AppColors.gold, size: 36),
            ),
            // Top highlight
            Positioned(
              top: 14,
              left: 22,
              child: Container(
                width: 34,
                height: 12,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(colors: [
                    Colors.white.withOpacity(0.15),
                    Colors.transparent
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildHeader() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Welcome\nBack',
            style: TextStyles.h1.copyWith(
                fontSize: 36,
                color: Colors.white,
                fontWeight: FontWeight.w800,
                height: 1.1,
                letterSpacing: -0.5)),
        const SizedBox(height: 10),
        Container(
          width: 32,
          height: 2,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [AppColors.gold, AppColors.goldLight]),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(height: 10),
        Text('Sign in to continue your spiritual journey',
            style: TextStyles.bodyMediumDark
                .copyWith(color: AppColors.darkTextSecondary, height: 1.5)),
      ]);

  Widget _buildEmail() => _fieldSection(
        label: 'Email Address',
        icon: Icons.alternate_email_rounded,
        focused: _focusedField == 0,
        child: TextFormField(
          controller: _emailCtrl,
          keyboardType: TextInputType.emailAddress,
          style: TextStyles.bodyMediumDark
              .copyWith(color: AppColors.darkTextPrimary),
          onTap: () => setState(() => _focusedField = 0),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Email is required';
            if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,}$').hasMatch(v.trim())) {
              return 'Enter a valid email';
            }
            return null;
          },
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: _inputDeco('you@example.com',
              Icons.alternate_email_rounded, _focusedField == 0),
        ),
      );

  Widget _buildPassword() => _fieldSection(
        label: 'Password',
        icon: Icons.lock_outline_rounded,
        focused: _focusedField == 1,
        child: TextFormField(
          controller: _passCtrl,
          obscureText: _hidePass,
          style: TextStyles.bodyMediumDark
              .copyWith(color: AppColors.darkTextPrimary),
          onTap: () => setState(() => _focusedField = 1),
          validator: (v) =>
              (v == null || v.isEmpty) ? 'Password is required' : null,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: _inputDeco(
            'Enter your password',
            Icons.lock_outline_rounded,
            _focusedField == 1,
            suffix: IconButton(
              onPressed: () => setState(() => _hidePass = !_hidePass),
              icon: Icon(
                  _hidePass
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: AppColors.darkTextMuted,
                  size: 20),
            ),
          ),
        ),
      );

  Widget _fieldSection(
      {required String label,
      required IconData icon,
      required bool focused,
      required Widget child}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.only(left: 2, bottom: 8),
        child: Row(children: [
          Icon(icon,
              size: 13,
              color: focused ? AppColors.gold : AppColors.darkTextMuted),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyles.bodySmall.copyWith(
                  color: focused ? AppColors.gold : AppColors.darkTextSecondary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  fontSize: 11)),
        ]),
      ),
      child,
    ]);
  }

  InputDecoration _inputDeco(String hint, IconData icon, bool focused,
      {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyles.bodyMedium.copyWith(color: AppColors.darkTextMuted),
      prefixIcon: Icon(icon,
          color: focused ? AppColors.gold : AppColors.darkTextMuted, size: 18),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppColors.darkBgCardUp,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder)),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkBorder)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.5)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5)),
      errorStyle: TextStyles.bodySmall.copyWith(color: AppColors.error),
    );
  }

  Widget _buildForgotRow() => Align(
        alignment: Alignment.centerRight,
        child: TextButton(
          onPressed: _forgotPass,
          style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4)),
          child: Text('Forgot Password?',
              style: TextStyles.bodySmall.copyWith(
                  color: AppColors.gold, fontWeight: FontWeight.w600)),
        ),
      );

  Widget _buildSignInBtn() => AnimatedBuilder(
        animation: _glowCtrl,
        builder: (_, __) => GestureDetector(
          onTap: _loading ? null : _login,
          child: Container(
            width: double.infinity,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(colors: [
                AppColors.goldDark,
                AppColors.gold,
                AppColors.goldLight,
                AppColors.gold
              ]),
              boxShadow: [
                BoxShadow(
                    color: AppColors.gold.withOpacity(0.4 * _glow.value),
                    blurRadius: 28,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Center(
              child: _loading
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.5, color: Color(0xFF080808)))
                  : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('Sign In',
                          style: TextStyles.buttonLarge.copyWith(
                              color: const Color(0xFF080808),
                              fontWeight: FontWeight.w800)),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded,
                          color: Color(0xFF080808), size: 20),
                    ]),
            ),
          ),
        ),
      );

  Widget _buildDivider() => Row(children: [
        Expanded(
            child: Container(
                height: 1,
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [Colors.transparent, AppColors.darkBorder])))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('OR',
              style: TextStyles.label
                  .copyWith(color: AppColors.darkTextMuted, fontSize: 10)),
        ),
        Expanded(
            child: Container(
                height: 1,
                decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        colors: [AppColors.darkBorder, Colors.transparent])))),
      ]);

  Widget _buildSignUpRow() => Center(
        child: RichText(
            text: TextSpan(children: [
          TextSpan(
              text: "Don't have an account?  ",
              style: TextStyles.bodySmall
                  .copyWith(color: AppColors.darkTextMuted)),
          WidgetSpan(
              child: GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SignupScreen())),
            child: Text('Create Account',
                style: TextStyles.bodySmall.copyWith(
                    color: AppColors.gold, fontWeight: FontWeight.w700)),
          )),
        ])),
      );
}

// Background painter
class _AuthBgPainter extends CustomPainter {
  final double rot;
  const _AuthBgPainter({required this.rot});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.gold.withOpacity(0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(rot * 0.01);
    canvas.translate(-size.width / 2, -size.height / 2);
    const cell = 72.0;
    for (int r = -1; r < (size.height / cell).ceil() + 2; r++) {
      for (int c = -1; c < (size.width / cell).ceil() + 2; c++) {
        final cx = c * cell + (r.isOdd ? cell / 2 : 0.0);
        final cy = r * cell;
        _draw8(canvas, Offset(cx, cy.toDouble()), cell * 0.33, p);
      }
    }
    canvas.restore();
  }

  void _draw8(Canvas canvas, Offset c, double r, Paint p) {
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
  bool shouldRepaint(_AuthBgPainter o) => o.rot != rot;
}
