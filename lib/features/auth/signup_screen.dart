import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math' as math;

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});
  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen>
    with TickerProviderStateMixin {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _loading = false;
  bool _hidePass = true;
  bool _hideConfirm = true;
  bool _terms = false;
  int _focusedField = -1;

  late final AnimationController _entryCtrl;
  late final AnimationController _bgCtrl;
  late final AnimationController _glowCtrl;
  late final AnimationController _iconFloatCtrl;

  late final Animation<double> _entryFade;
  late final Animation<double> _bgRot;
  late final Animation<double> _glow;
  late final Animation<double> _iconFloat;

  late final List<Animation<Offset>> _slides;
  late final List<Animation<double>> _fades;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF080808),
    ));

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1300))
      ..forward();
    _entryFade = CurvedAnimation(
        parent: _entryCtrl,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut));

    _bgCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 60))
          ..repeat();
    _bgRot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgCtrl);

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    _iconFloatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3200))
      ..repeat(reverse: true);
    _iconFloat = Tween<double>(begin: -8.0, end: 8.0).animate(
        CurvedAnimation(parent: _iconFloatCtrl, curve: Curves.easeInOut));

    // 7 stagger items: icon, header, field×4, button
    _slides = List.generate(
        7,
        (i) => Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero)
            .animate(CurvedAnimation(
                parent: _entryCtrl,
                curve: Interval(i * 0.06, 0.45 + i * 0.06,
                    curve: Curves.easeOutCubic))));
    _fades = List.generate(
        7,
        (i) => Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
            parent: _entryCtrl,
            curve: Interval(i * 0.06, 0.5 + i * 0.06, curve: Curves.easeIn))));
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _entryCtrl.dispose();
    _bgCtrl.dispose();
    _glowCtrl.dispose();
    _iconFloatCtrl.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_terms) {
      _snack('Please accept the Terms & Conditions.', AppColors.warning);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailCtrl.text.trim(), password: _passCtrl.text.trim());
      await cred.user?.updateDisplayName(_nameCtrl.text.trim());
      if (mounted) {
        _snack('Account created! Sign in now. ✨', AppColors.success);
        await Future.delayed(const Duration(milliseconds: 1000));
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const LoginScreen(),
            transitionsBuilder: (_, a, __, c) =>
                FadeTransition(opacity: a, child: c),
            transitionDuration: const Duration(milliseconds: 500),
          ),
          (_) => false,
        );
      }
    } on FirebaseAuthException catch (e) {
      _snack(_firebaseMsg(e.code), AppColors.error);
    } catch (_) {
      _snack('Something went wrong. Try again.', AppColors.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _firebaseMsg(String code) => switch (code) {
        'email-already-in-use' => 'This email is already registered.',
        'weak-password' => 'Password must be at least 6 characters.',
        'invalid-email' => 'Invalid email format.',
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
        // Bg
        AnimatedBuilder(
            animation: _bgRot,
            builder: (_, __) => CustomPaint(
                painter: _SignupBgPainter(rot: _bgRot.value), size: size)),
        // Glow
        AnimatedBuilder(
          animation: _glow,
          builder: (_, __) => Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.6),
                radius: 0.75,
                colors: [
                  AppColors.gold.withOpacity(0.07 * _glow.value),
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
                      const SizedBox(height: 28),
                      // 3D person icon
                      _stagger(0, Center(child: _buildPersonIcon())),
                      const SizedBox(height: 24),
                      // Header
                      _stagger(1, _buildHeader()),
                      const SizedBox(height: 30),
                      // Fields
                      _stagger(
                          2,
                          _field('Full Name', Icons.person_outline_rounded, 0,
                              _nameCtrl,
                              hint: 'Ahmed Malik',
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Name is required'
                                  : null)),
                      const SizedBox(height: 14),
                      _stagger(
                          3,
                          _field('Email Address', Icons.alternate_email_rounded,
                              1, _emailCtrl,
                              hint: 'you@example.com',
                              keyboardType: TextInputType.emailAddress,
                              validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Email is required';
                            }
                            if (!RegExp(r'^[\w-.]+@([\w-]+\.)+[\w]{2,}$')
                                .hasMatch(v.trim())) {
                              return 'Enter a valid email';
                            }
                            return null;
                          })),
                      const SizedBox(height: 14),
                      _stagger(
                          4,
                          _field('Password', Icons.lock_outline_rounded, 2,
                              _passCtrl,
                              hint: 'Min. 8 characters',
                              obscure: _hidePass,
                              toggle: () =>
                                  setState(() => _hidePass = !_hidePass),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Password is required';
                                }
                                if (v.length < 8) {
                                  return 'Password must be at least 8 characters';
                                }
                                return null;
                              })),
                      const SizedBox(height: 14),
                      _stagger(
                          5,
                          _field('Confirm Password', Icons.lock_outline_rounded,
                              3, _confirmCtrl,
                              hint: 'Re-enter password',
                              obscure: _hideConfirm,
                              toggle: () =>
                                  setState(() => _hideConfirm = !_hideConfirm),
                              validator: (v) {
                                if (v == null || v.isEmpty) {
                                  return 'Please confirm your password';
                                }
                                if (v != _passCtrl.text) {
                                  return 'Passwords do not match';
                                }
                                return null;
                              })),
                      const SizedBox(height: 22),
                      // Terms
                      _stagger(5, _buildTerms()),
                      const SizedBox(height: 26),
                      // Sign up button
                      _stagger(6, _buildSignUpBtn()),
                      const SizedBox(height: 30),
                      _buildDivider(),
                      const SizedBox(height: 24),
                      _buildSignInRow(),
                      const SizedBox(height: 44),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _stagger(int i, Widget child) => SlideTransition(
        position: _slides[i],
        child: FadeTransition(opacity: _fades[i], child: child),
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

  Widget _buildPersonIcon() {
    return AnimatedBuilder(
      animation: Listenable.merge([_iconFloatCtrl, _glowCtrl]),
      builder: (_, __) => Transform.translate(
        offset: Offset(0, _iconFloat.value * 0.55),
        child: SizedBox(
          width: 110,
          height: 110,
          child: Stack(alignment: Alignment.center, children: [
            // Glow ring
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppColors.gold.withOpacity(0.15 * _glow.value),
                  Colors.transparent
                ]),
              ),
            ),
            // Shadow
            Transform.translate(
              offset: const Offset(4, 6),
              child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withOpacity(0.06))),
            ),
            // Circle
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment(-0.7, -0.9),
                  end: Alignment(0.7, 0.9),
                  colors: [
                    Color(0xFF1E1808),
                    Color(0xFF0D0A05),
                    Color(0xFF080808)
                  ],
                ),
                border: Border.all(
                    color: AppColors.gold.withOpacity(0.6), width: 1.5),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.gold.withOpacity(0.22 * _glow.value),
                      blurRadius: 28,
                      spreadRadius: 2),
                  const BoxShadow(color: Colors.black, blurRadius: 10),
                ],
              ),
              child: const Icon(Icons.person_add_outlined,
                  color: AppColors.gold, size: 34),
            ),
            // Highlight
            Positioned(
              top: 12,
              left: 18,
              child: Container(
                width: 30,
                height: 11,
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
        Text('Create\nAccount',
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
        Text('Begin your spiritual journey with us',
            style: TextStyles.bodyMediumDark
                .copyWith(color: AppColors.darkTextSecondary, height: 1.5)),
      ]);

  Widget _field(
    String label,
    IconData icon,
    int fieldIdx,
    TextEditingController ctrl, {
    required String hint,
    bool obscure = false,
    VoidCallback? toggle,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    final focused = _focusedField == fieldIdx;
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
      TextFormField(
        controller: ctrl,
        obscureText: obscure,
        keyboardType: keyboardType,
        style: TextStyles.bodyMediumDark
            .copyWith(color: AppColors.darkTextPrimary),
        onTap: () => setState(() => _focusedField = fieldIdx),
        validator: validator,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
              TextStyles.bodyMedium.copyWith(color: AppColors.darkTextMuted),
          prefixIcon: Icon(icon,
              color: focused ? AppColors.gold : AppColors.darkTextMuted,
              size: 18),
          suffixIcon: toggle != null
              ? IconButton(
                  onPressed: toggle,
                  icon: Icon(
                      obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.darkTextMuted,
                      size: 20))
              : null,
          filled: true,
          fillColor: AppColors.darkBgCardUp,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
        ),
      ),
    ]);
  }

  Widget _buildTerms() => GestureDetector(
        onTap: () => setState(() => _terms = !_terms),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: _terms ? AppColors.gold : Colors.transparent,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                  color: _terms ? AppColors.gold : AppColors.darkBorder,
                  width: 1.5),
              boxShadow: _terms
                  ? [
                      BoxShadow(
                          color: AppColors.gold.withOpacity(0.3), blurRadius: 8)
                    ]
                  : [],
            ),
            child: _terms
                ? const Icon(Icons.check_rounded,
                    size: 14, color: Color(0xFF080808))
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Text.rich(TextSpan(children: [
            TextSpan(
                text: 'I agree to the ',
                style: TextStyles.bodySmall
                    .copyWith(color: AppColors.darkTextMuted)),
            TextSpan(
                text: 'Terms & Conditions',
                style: TextStyles.bodySmall.copyWith(
                    color: AppColors.gold, fontWeight: FontWeight.w700)),
            TextSpan(
                text: ' and ',
                style: TextStyles.bodySmall
                    .copyWith(color: AppColors.darkTextMuted)),
            TextSpan(
                text: 'Privacy Policy',
                style: TextStyles.bodySmall.copyWith(
                    color: AppColors.gold, fontWeight: FontWeight.w700)),
          ]))),
        ]),
      );

  Widget _buildSignUpBtn() => AnimatedBuilder(
        animation: _glowCtrl,
        builder: (_, __) => GestureDetector(
          onTap: _loading ? null : _signup,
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
                      Text('Create Account',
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

  Widget _buildSignInRow() => Center(
        child: RichText(
            text: TextSpan(children: [
          TextSpan(
              text: 'Already have an account?  ',
              style: TextStyles.bodySmall
                  .copyWith(color: AppColors.darkTextMuted)),
          WidgetSpan(
              child: GestureDetector(
            onTap: () => Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const LoginScreen())),
            child: Text('Sign In',
                style: TextStyles.bodySmall.copyWith(
                    color: AppColors.gold, fontWeight: FontWeight.w700)),
          )),
        ])),
      );
}

class _SignupBgPainter extends CustomPainter {
  final double rot;
  const _SignupBgPainter({required this.rot});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.gold.withOpacity(0.032)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-rot * 0.009); // opposite direction from login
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
  bool shouldRepaint(_SignupBgPainter o) => o.rot != rot;
}
