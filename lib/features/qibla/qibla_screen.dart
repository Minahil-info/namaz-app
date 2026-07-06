import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';

// ═══════════════════════════════════════════════════════════════════
//  PUBSPEC DEPENDENCIES:
//    flutter_compass: ^0.7.0
//    geolocator: ^11.0.0
//
//  android/app/src/main/AndroidManifest.xml  (inside <manifest>):
//    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
//    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
//    <uses-feature android:name="android.hardware.sensor.compass" android:required="true"/>
//
//  ios/Runner/Info.plist:
//    <key>NSLocationWhenInUseUsageDescription</key>
//    <string>Qibla direction ke liye location needed hai</string>
// ═══════════════════════════════════════════════════════════════════

// ── Makkah ──────────────────────────────────────────
const double _makkahLat = 21.4225;
const double _makkahLng = 39.8262;

// ── Qibla bearing (degrees from North, clockwise) ──
double _calcQibla(double lat, double lng) {
  final dLng = (_makkahLng - lng) * math.pi / 180;
  final lat1 = lat * math.pi / 180;
  const lat2 = _makkahLat * math.pi / 180;
  final y = math.sin(dLng) * math.cos(lat2);
  final x = math.cos(lat1) * math.sin(lat2) -
      math.sin(lat1) * math.cos(lat2) * math.cos(dLng);
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

// ── Haversine distance km ──
double _calcDist(double lat, double lng) {
  const r = 6371.0;
  final dLa = (_makkahLat - lat) * math.pi / 180;
  final dLo = (_makkahLng - lng) * math.pi / 180;
  final a = math.sin(dLa / 2) * math.sin(dLa / 2) +
      math.cos(lat * math.pi / 180) *
          math.cos(_makkahLat * math.pi / 180) *
          math.sin(dLo / 2) *
          math.sin(dLo / 2);
  return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

// ── Cardinal direction string ──
String _cardinal(double deg) {
  const d = [
    'N',
    'NNE',
    'NE',
    'ENE',
    'E',
    'ESE',
    'SE',
    'SSE',
    'S',
    'SSW',
    'SW',
    'WSW',
    'W',
    'WNW',
    'NW',
    'NNW'
  ];
  return d[((deg % 360 + 360) % 360 / 22.5).floor() % 16];
}

// ═══════════════════════════════════════════════════════════════════
//  QIBLA SCREEN
// ═══════════════════════════════════════════════════════════════════
class QiblaScreen extends StatefulWidget {
  const QiblaScreen({super.key});
  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen>
    with TickerProviderStateMixin {
  // ── Data ──────────────────────────────────────────
  double _heading = 0.0; // current phone compass heading (0-360)
  double? _qibla; // bearing to Makkah from user's location
  double _distance = 0.0; // km to Makkah
  bool _loading = true;
  bool _permErr = false;
  bool _noSensor = false;
  bool _aligned = false; // phone is pointing at Qibla

  // ── Stream ────────────────────────────────────────
  StreamSubscription<CompassEvent>? _compassSub;

  // ── Animations ────────────────────────────────────
  late final AnimationController _glowCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _glowAnim;
  late final Animation<double> _pulseAnim;

  // ─────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    // Glow animation — always running
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _glowAnim = Tween<double>(begin: .3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    // Pulse animation — runs only when aligned
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.05)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _startCompass();
    _getLocation();
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    _glowCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  // ─────────────────────────────────────────────────
  //  START COMPASS STREAM
  //  ✅ FIX: Subscribe in initState, call setState on every event
  //         so the UI rebuilds on every sensor update
  // ─────────────────────────────────────────────────
  void _startCompass() {
    // Check if sensor exists first
    if (FlutterCompass.events == null) {
      setState(() => _noSensor = true);
      return;
    }

    _compassSub = FlutterCompass.events!.listen(
      (CompassEvent event) {
        if (!mounted) return;

        final h = event.heading;
        if (h == null) return; // sensor not ready

        // Is phone now pointing at Qibla? (within ±4 degrees)
        final nowAligned =
            _qibla != null && (((h - _qibla! + 540) % 360) - 180).abs() < 4.0;

        // Haptic + pulse when alignment just achieved
        if (nowAligned && !_aligned) {
          HapticFeedback.mediumImpact();
          _pulseCtrl.repeat(reverse: true);
        } else if (!nowAligned && _aligned) {
          _pulseCtrl.stop();
          _pulseCtrl.reset();
        }

        // ✅ setState triggers full rebuild → compass redraws
        setState(() {
          _heading = h;
          _aligned = nowAligned;
        });
      },
      onError: (_) {
        if (mounted) setState(() => _noSensor = true);
      },
    );
  }

  // ─────────────────────────────────────────────────
  //  GET GPS LOCATION
  // ─────────────────────────────────────────────────
  Future<void> _getLocation() async {
    if (mounted) {
      setState(() {
        _loading = true;
        _permErr = false;
      });
    }

    try {
      // Request permission
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _permErr = true;
            _loading = false;
          });
        }
        return;
      }

      // Ensure location service is on
      if (!await Geolocator.isLocationServiceEnabled()) {
        await Geolocator.openLocationSettings();
      }

      // Get position
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 15),
      );

      if (!mounted) return;

      final qibla = _calcQibla(pos.latitude, pos.longitude);
      final dist = _calcDist(pos.latitude, pos.longitude);

      setState(() {
        _qibla = qibla;
        _distance = dist;
        _loading = false;
      });
    } catch (e) {
      debugPrint('QiblaScreen location error: $e');
      if (mounted) setState(() => _loading = false);
    }
  }

  // ─────────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Stack(children: [
        // Subtle gold ambient glow
        AnimatedBuilder(
          animation: _glowAnim,
          builder: (_, __) => Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -.6),
                radius: .85,
                colors: [
                  AppColors.gold.withOpacity(.07 * _glowAnim.value),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // Islamic star background pattern (static)
        CustomPaint(
          painter: _BgPattern(),
          size: MediaQuery.of(context).size,
        ),

        // Main content
        SafeArea(
          child: _loading
              ? _buildLoading()
              : _permErr
                  ? _buildPermError()
                  : _noSensor
                      ? _buildNoSensor()
                      : _buildCompass(),
        ),
      ]),
    );
  }

  // ─────────────────────────────────────────────────
  //  LOADING
  // ─────────────────────────────────────────────────
  Widget _buildLoading() => Column(children: [
        _topBar(),
        Expanded(
            child: Center(
                child: AnimatedBuilder(
          animation: _glowAnim,
          builder: (_, __) => Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.darkBgCard,
                border: Border.all(
                  color: AppColors.gold.withOpacity(.55 * _glowAnim.value),
                  width: 1.6,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.gold.withOpacity(.18 * _glowAnim.value),
                    blurRadius: 30,
                  )
                ],
              ),
              child: const Center(
                  child: Text('🕋', style: TextStyle(fontSize: 40))),
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation(AppColors.gold),
              ),
            ),
            const SizedBox(height: 14),
            const Text('آپ کی جگہ معلوم ہو رہی ہے…',
                style: TextStyle(
                  fontFamily: 'Nastaliq',
                  fontSize: 13,
                  color: AppColors.darkTextMuted,
                  height: 1.5,
                )),
          ]),
        ))),
      ]);

  // ─────────────────────────────────────────────────
  //  PERMISSION ERROR
  // ─────────────────────────────────────────────────
  Widget _buildPermError() => Column(children: [
        _topBar(),
        Expanded(
            child: Center(
                child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.darkBgCard,
                border: Border.all(color: AppColors.error.withOpacity(.5)),
              ),
              child: const Center(
                  child: Icon(
                Icons.location_off_rounded,
                color: AppColors.error,
                size: 38,
              )),
            ),
            const SizedBox(height: 20),
            Text('Location Permission\nZaroor Hai',
                style: TextStyles.heading3Dark.copyWith(fontSize: 16),
                textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text(
              'Qibla direction calculate karne ke liye\n'
              'GPS permission allow karo.',
              style: TextStyles.bodySmallDark.copyWith(
                color: AppColors.darkTextMuted,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 28),
            _goldBtn('Allow Permission', _getLocation),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: Geolocator.openAppSettings,
              child: Text('Open App Settings',
                  style: TextStyles.bodySmallDark.copyWith(
                    color: AppColors.gold,
                    decoration: TextDecoration.underline,
                  )),
            ),
          ]),
        ))),
      ]);

  // ─────────────────────────────────────────────────
  //  NO SENSOR
  // ─────────────────────────────────────────────────
  Widget _buildNoSensor() => Column(children: [
        _topBar(),
        Expanded(
            child: Center(
                child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('🧭', style: TextStyle(fontSize: 60)),
            const SizedBox(height: 20),
            Text('Compass Sensor\nNahi Mila',
                style: TextStyles.heading3Dark.copyWith(fontSize: 16),
                textAlign: TextAlign.center),
            const SizedBox(height: 10),
            Text('Is device mein magnetometer sensor nahi hai.',
                style: TextStyles.bodySmallDark.copyWith(
                  color: AppColors.darkTextMuted,
                  height: 1.6,
                ),
                textAlign: TextAlign.center),
          ]),
        ))),
      ]);

  // ─────────────────────────────────────────────────
  //  MAIN COMPASS UI
  // ─────────────────────────────────────────────────
  Widget _buildCompass() {
    final sw = MediaQuery.of(context).size.width;
    final compassDiam = sw * 0.75;

    // ── Rotation angles ──────────────────────────
    // Compass disk rotates OPPOSITE to phone heading
    // so N label always stays pointing toward real North
    final double diskRad = -_heading * math.pi / 180;

    // Qibla needle = disk rotation + qibla bearing
    // Result: needle points toward Makkah in world space
    final double needleRad = diskRad + (_qibla ?? 0.0) * math.pi / 180;

    // How far off from Qibla, and which way to turn
    final double diff = _qibla != null
        ? ((((_heading - _qibla!) % 360) + 540) % 360) - 180
        : 0.0;
    final bool turnLeft = diff > 0;

    return Column(children: [
      _topBar(),
      const SizedBox(height: 8),

      // ── Degree panel ──
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: _degreesPanel(diff, turnLeft),
      ),

      const SizedBox(height: 20),

      // ══════════ COMPASS ════════════════════════
      // ✅ FIX: AnimatedBuilder uses _glowCtrl + _pulseCtrl
      // ✅ FIX: CompassDisc gets _heading as param → shouldRepaint works
      AnimatedBuilder(
        animation: Listenable.merge([_glowCtrl, _pulseCtrl]),
        builder: (_, __) {
          return Transform.scale(
            scale: _aligned ? _pulseAnim.value : 1.0,
            child: SizedBox(
              width: compassDiam,
              height: compassDiam,
              child: Stack(alignment: Alignment.center, children: [
                // Outer ambient glow ring
                Container(
                  width: compassDiam,
                  height: compassDiam,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        (_aligned ? AppColors.asr : AppColors.gold).withOpacity(
                            _aligned
                                ? .24 * _glowAnim.value
                                : .10 * _glowAnim.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),

                // ── ROTATING COMPASS DISC ──
                // Receives _heading so painter repaints on each change
                Transform.rotate(
                  angle: diskRad,
                  filterQuality: FilterQuality.high,
                  child: CustomPaint(
                    size: Size(compassDiam, compassDiam),
                    painter: _CompassDiscPainter(heading: _heading),
                  ),
                ),

                // ── QIBLA NEEDLE (world-fixed) ──
                Transform.rotate(
                  angle: needleRad,
                  filterQuality: FilterQuality.high,
                  child: CustomPaint(
                    size: Size(compassDiam * .60, compassDiam * .60),
                    painter: _QiblaNeedlePainter(
                      aligned: _aligned,
                      glow: _glowAnim.value,
                    ),
                  ),
                ),

                // ── Center Kaaba button ──
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(colors: [
                      Color(0xFF221600),
                      AppColors.darkBg,
                    ]),
                    border: Border.all(
                      color: _aligned
                          ? AppColors.asr.withOpacity(.9)
                          : AppColors.gold.withOpacity(.8),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (_aligned ? AppColors.asr : AppColors.gold)
                            .withOpacity(.38 * _glowAnim.value),
                        blurRadius: 24,
                        spreadRadius: 1,
                      )
                    ],
                  ),
                  child: const Center(
                    child: Text('🕋', style: TextStyle(fontSize: 26)),
                  ),
                ),

                // ── "Facing Qibla!" badge ──
                if (_aligned)
                  Positioned(
                    bottom: compassDiam * .04,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(colors: [
                          AppColors.asr,
                          Color(0xFF1A9060),
                        ]),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.asr.withOpacity(.45),
                            blurRadius: 18,
                          )
                        ],
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.check_circle_rounded,
                            size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        Text('Facing Qibla!',
                            style: TextStyles.label.copyWith(
                              color: Colors.white,
                              fontSize: 10,
                              letterSpacing: .5,
                            )),
                      ]),
                    ),
                  ),
              ]),
            ),
          );
        },
      ),

      const SizedBox(height: 16),

      // ── Turn guidance ──
      if (!_aligned && _qibla != null) _turnHint(diff, turnLeft),

      // ── Qibla location text ──
      if (_qibla != null)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Makkah ${_cardinal(_qibla!)} (${_qibla!.toStringAsFixed(1)}°) direction mein',
            style: TextStyles.bodySmallDark.copyWith(
              color: AppColors.darkTextMuted,
              fontSize: 11,
            ),
          ),
        ),

      const Spacer(),

      // ── Distance + tip ──
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(children: [
          _distanceCard(),
          const SizedBox(height: 10),
          _calibrateTip(),
        ]),
      ),
    ]);
  }

  // ─────────────────────────────────────────────────
  //  TOP BAR
  // ─────────────────────────────────────────────────
  Widget _topBar() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Row(children: [
          _iconBtn(
              Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Qibla Direction',
                  style: TextStyles.bodyLargeDark.copyWith(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  )),
              const Text('اتجاہِ قبلہ',
                  style: TextStyle(
                    fontFamily: 'AlMajeed',
                    fontSize: 12,
                    color: AppColors.gold,
                    height: 1.4,
                  )),
            ],
          )),
          _iconBtn(Icons.my_location_rounded, _getLocation),
        ]),
      );

  // ─────────────────────────────────────────────────
  //  DEGREES PANEL
  // ─────────────────────────────────────────────────
  Widget _degreesPanel(double diff, bool turnLeft) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: AppColors.darkBgCard,
        border: Border.all(color: AppColors.darkBorderGold),
      ),
      child: Row(children: [
        // Compass heading
        Expanded(
            child: Column(children: [
          const Text('🧭', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text('${_heading.toStringAsFixed(0)}°',
              style: TextStyles.goldText.copyWith(
                color: AppColors.fajr,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              )),
          Text('Compass',
              style: TextStyles.label.copyWith(
                color: AppColors.darkTextMuted,
                fontSize: 8,
              )),
        ])),

        Container(width: 1, height: 46, color: AppColors.darkBorder),

        // Qibla angle
        Expanded(
            child: Column(children: [
          const Text('🕋', style: TextStyle(fontSize: 18)),
          const SizedBox(height: 4),
          Text(_qibla != null ? '${_qibla!.toStringAsFixed(0)}°' : '---',
              style: TextStyles.goldText.copyWith(
                color: AppColors.gold,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              )),
          Text('Qibla',
              style: TextStyles.label.copyWith(
                color: AppColors.darkTextMuted,
                fontSize: 8,
              )),
        ])),

        Container(width: 1, height: 46, color: AppColors.darkBorder),

        // Difference / aligned
        Expanded(
          child: _aligned
              ? Column(children: [
                  const Text('✅', style: TextStyle(fontSize: 18)),
                  const SizedBox(height: 4),
                  Text('Aligned!',
                      style: TextStyles.goldText.copyWith(
                        color: AppColors.asr,
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                      )),
                  Text('On Qibla',
                      style: TextStyles.label.copyWith(
                        color: AppColors.asr,
                        fontSize: 8,
                      )),
                ])
              : Column(children: [
                  Icon(
                    turnLeft
                        ? Icons.rotate_left_rounded
                        : Icons.rotate_right_rounded,
                    color: AppColors.maghrib,
                    size: 22,
                  ),
                  const SizedBox(height: 2),
                  Text('${diff.abs().toStringAsFixed(0)}°',
                      style: TextStyles.goldText.copyWith(
                        color: AppColors.maghrib,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      )),
                  Text(turnLeft ? '← Left' : 'Right →',
                      style: TextStyles.label.copyWith(
                        color: AppColors.darkTextMuted,
                        fontSize: 8,
                      )),
                ]),
        ),
      ]),
    );
  }

  // ─────────────────────────────────────────────────
  //  TURN HINT
  // ─────────────────────────────────────────────────
  Widget _turnHint(double diff, bool turnLeft) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.darkBgCard,
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(
            turnLeft ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded,
            color: AppColors.gold,
            size: 18,
          ),
          const SizedBox(width: 8),
          Text(
            turnLeft
                ? '← ${diff.abs().toStringAsFixed(0)}° baayein ghomaiye'
                : '${diff.abs().toStringAsFixed(0)}° daayein ghomaiye →',
            style: TextStyles.bodySmallDark.copyWith(
              color: AppColors.gold,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ]),
      );

  // ─────────────────────────────────────────────────
  //  DISTANCE CARD
  // ─────────────────────────────────────────────────
  Widget _distanceCard() => AnimatedBuilder(
        animation: _glowAnim,
        builder: (_, __) => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: const Alignment(-1, -.8),
              end: const Alignment(1, .8),
              colors: [
                AppColors.gold.withOpacity(.12),
                AppColors.darkBgCard,
                AppColors.gold.withOpacity(.05),
              ],
            ),
            border: Border.all(color: AppColors.gold.withOpacity(.38)),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withOpacity(.06 * _glowAnim.value),
                blurRadius: 18,
              )
            ],
          ),
          child: Row(children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(colors: [
                  Color(0xFF1C1200),
                  AppColors.darkBgCard,
                ]),
                border: Border.all(color: AppColors.gold.withOpacity(.4)),
              ),
              child: const Center(
                  child: Text('🕌', style: TextStyle(fontSize: 24))),
            ),
            const SizedBox(width: 14),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MAKKAH SE DOORI',
                  style: TextStyles.label.copyWith(
                    color: AppColors.darkTextMuted,
                    fontSize: 7,
                    letterSpacing: 1.5,
                  )),
              const SizedBox(height: 3),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  _distance > 0 ? _distance.toStringAsFixed(0) : '---',
                  style: TextStyles.goldLarge.copyWith(fontSize: 30),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Text('km',
                      style: TextStyles.bodyMediumDark.copyWith(
                        color: AppColors.goldLight,
                        fontSize: 14,
                      )),
                ),
              ]),
            ]),
            const Spacer(),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('🕋', style: TextStyle(fontSize: 26)),
              const SizedBox(height: 4),
              Text('Al-Masjid',
                  style: TextStyles.label.copyWith(
                    color: AppColors.darkTextMuted,
                    fontSize: 8,
                  )),
              Text('al-Haram',
                  style: TextStyles.label.copyWith(
                    color: AppColors.darkTextMuted,
                    fontSize: 8,
                  )),
            ]),
          ]),
        ),
      );

  // ─────────────────────────────────────────────────
  //  CALIBRATE TIP
  // ─────────────────────────────────────────────────
  Widget _calibrateTip() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.darkBgCard,
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Row(children: [
          const Text('♾️', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
              child: Text(
            'Compass theek karne ke liye phone ko '
            'figure-8 mein hawa mein ghomao.',
            style: TextStyles.bodySmallDark.copyWith(
              color: AppColors.darkTextMuted,
              fontSize: 10,
              height: 1.5,
            ),
          )),
        ]),
      );

  // ─────────────────────────────────────────────────
  Widget _iconBtn(IconData ic, VoidCallback fn) => GestureDetector(
        onTap: fn,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.darkBgCard,
            border: Border.all(color: AppColors.darkBorder),
          ),
          child: Icon(ic, size: 16, color: AppColors.darkTextSecondary),
        ),
      );

  Widget _goldBtn(String label, VoidCallback fn) => GestureDetector(
        onTap: fn,
        child: Container(
          height: 50,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: const LinearGradient(
                colors: [AppColors.goldDark, AppColors.gold]),
          ),
          child: Center(
              child: Text(label,
                  style: TextStyles.buttonMedium
                      .copyWith(color: AppColors.darkBg))),
        ),
      );
}

// ═══════════════════════════════════════════════════════════════════
//  COMPASS DISC PAINTER
//
//  ✅ FIX 1: `heading` field passed in → shouldRepaint returns true
//            every time heading changes → painter redraws every frame
//
//  ✅ FIX 2: text uses tp.paint(canvas, offset) NOT tp.paragraph!
//            (tp.paragraph! crashes silently on many Flutter versions)
// ═══════════════════════════════════════════════════════════════════
class _CompassDiscPainter extends CustomPainter {
  final double heading; // ← receives current heading from setState

  const _CompassDiscPainter({required this.heading});

  // ✅ CRITICAL: This is what was broken before.
  // Without a changing value here, shouldRepaint returns false
  // and the canvas NEVER updates → compass appears frozen.
  @override
  bool shouldRepaint(_CompassDiscPainter old) => old.heading != heading;

  @override
  void paint(Canvas canvas, Size sz) {
    final cx = sz.width / 2;
    final cy = sz.height / 2;
    final R = sz.width / 2;

    // ── Background fill ──
    canvas.drawCircle(
      Offset(cx, cy),
      R,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0xFF1A1000),
            Color(0xFF0D0800),
            AppColors.darkBg,
          ],
          stops: [0, .5, 1],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: R)),
    );

    // ── Outer gold ring ──
    canvas.drawCircle(
        Offset(cx, cy),
        R - 1.0,
        Paint()
          ..color = AppColors.gold.withOpacity(.68)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8);

    // ── Inner rings ──
    for (final rr in [.92, .87]) {
      canvas.drawCircle(
          Offset(cx, cy),
          R * rr,
          Paint()
            ..color = AppColors.gold.withOpacity(.14)
            ..style = PaintingStyle.stroke
            ..strokeWidth = .5);
    }

    // ── Tick marks ──
    for (int deg = 0; deg < 360; deg++) {
      final major = deg % 90 == 0;
      final mid = deg % 45 == 0 && !major;
      final small = deg % 10 == 0 && !major && !mid;
      if (!major && !mid && !small) continue;

      final angle = (deg - 90) * math.pi / 180;
      final outer = R * .952;
      final len = major
          ? R * .14
          : mid
              ? R * .09
              : R * .05;

      canvas.drawLine(
        Offset(cx + outer * math.cos(angle), cy + outer * math.sin(angle)),
        Offset(cx + (outer - len) * math.cos(angle),
            cy + (outer - len) * math.sin(angle)),
        Paint()
          ..color = major
              ? AppColors.gold.withOpacity(.9)
              : AppColors.gold.withOpacity(mid ? .45 : .22)
          ..strokeWidth = major
              ? 1.9
              : mid
                  ? 1.0
                  : .5
          ..strokeCap = StrokeCap.round,
      );
    }

    // ── Cardinal labels (N E S W) ──
    _label(canvas, 'N', 0.0, cx, cy, R * .73, sz.width * .064,
        const Color(0xFFFF5555),
        bold: true);
    _label(canvas, 'E', 90.0, cx, cy, R * .73, sz.width * .053, AppColors.gold);
    _label(canvas, 'S', 180.0, cx, cy, R * .73, sz.width * .053,
        AppColors.darkTextSecondary);
    _label(
        canvas, 'W', 270.0, cx, cy, R * .73, sz.width * .053, AppColors.gold);

    // ── Intercardinals ──
    for (final d in [
      ('NE', 45.0),
      ('SE', 135.0),
      ('SW', 225.0),
      ('NW', 315.0),
    ]) {
      _label(canvas, d.$1, d.$2, cx, cy, R * .62, sz.width * .028,
          AppColors.gold.withOpacity(.38));
    }

    // ── Islamic star decoration (subtle) ──
    _star8(
        canvas,
        Offset(cx, cy),
        R * .36,
        Paint()
          ..color = AppColors.gold.withOpacity(.07)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .5);

    // ── North marker (red triangle at top of disc) ──
    final tri = Path()
      ..moveTo(cx, cy - R * .83)
      ..lineTo(cx - R * .028, cy - R * .70)
      ..lineTo(cx + R * .028, cy - R * .70)
      ..close();
    canvas.drawPath(tri, Paint()..color = const Color(0xFFFF5555));
  }

  // ✅ FIXED text drawing — uses tp.paint() which always works
  void _label(Canvas c, String text, double deg, double cx, double cy,
      double radius, double fontSize, Color color,
      {bool bold = false}) {
    final angle = (deg - 90) * math.pi / 180;
    final x = cx + radius * math.cos(angle);
    final y = cy + radius * math.sin(angle);

    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: bold ? FontWeight.w900 : FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(c, Offset(x - tp.width / 2, y - tp.height / 2));
  }

  void _star8(Canvas c, Offset o, double r, Paint p) {
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final a = i * math.pi / 8 - math.pi / 2;
      final d = i.isEven ? r : r * .42;
      i == 0
          ? path.moveTo(o.dx + d * math.cos(a), o.dy + d * math.sin(a))
          : path.lineTo(o.dx + d * math.cos(a), o.dy + d * math.sin(a));
    }
    path.close();
    c.drawPath(path, p);
  }
}

// ═══════════════════════════════════════════════════════════════════
//  QIBLA NEEDLE PAINTER
//  World-fixed — rotated in parent to always point toward Makkah
// ═══════════════════════════════════════════════════════════════════
class _QiblaNeedlePainter extends CustomPainter {
  final bool aligned;
  final double glow;
  const _QiblaNeedlePainter({required this.aligned, required this.glow});

  @override
  bool shouldRepaint(_QiblaNeedlePainter o) =>
      o.aligned != aligned || o.glow != glow;

  @override
  void paint(Canvas canvas, Size sz) {
    final cx = sz.width / 2;
    final cy = sz.height / 2;
    final R = sz.width / 2;

    final color = aligned ? AppColors.asr : AppColors.gold;

    // Arrow (tip = Qibla / top of widget)
    final arrow = Path()
      ..moveTo(cx, cy - R * .88) // tip
      ..lineTo(cx + R * .074, cy - R * .25) // right shoulder
      ..lineTo(cx + R * .040, cy + R * .06) // right base
      ..lineTo(cx - R * .040, cy + R * .06) // left base
      ..lineTo(cx - R * .074, cy - R * .25) // left shoulder
      ..close();

    // Glow effect
    canvas.drawPath(
        arrow,
        Paint()
          ..color = color.withOpacity(.28 * glow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12));

    // Gradient fill
    canvas.drawPath(
        arrow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: aligned
                ? [const Color(0xFF6AF0A6), AppColors.asr]
                : [AppColors.goldLight, AppColors.gold],
          ).createShader(Rect.fromLTWH(0, 0, sz.width, sz.height)));

    // Outline
    canvas.drawPath(
        arrow,
        Paint()
          ..color = color.withOpacity(.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = .9);

    // Opposite stub (S direction)
    canvas.drawPath(
      Path()
        ..moveTo(cx, cy + R * .22)
        ..lineTo(cx - R * .038, cy + R * .09)
        ..lineTo(cx + R * .038, cy + R * .09)
        ..close(),
      Paint()..color = AppColors.darkTextMuted.withOpacity(.5),
    );

    // Center pivot
    canvas.drawCircle(
        Offset(cx, cy), R * .068, Paint()..color = AppColors.darkBg);
    canvas.drawCircle(
        Offset(cx, cy),
        R * .068,
        Paint()
          ..color = color.withOpacity(.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    canvas.drawCircle(Offset(cx, cy), R * .028, Paint()..color = color);
  }
}

// ═══════════════════════════════════════════════════════════════════
//  BACKGROUND PATTERN
// ═══════════════════════════════════════════════════════════════════
class _BgPattern extends CustomPainter {
  @override
  void paint(Canvas canvas, Size sz) {
    final p = Paint()
      ..color = AppColors.gold.withOpacity(.022)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .4;

    const cell = 76.0;
    for (int row = -1; row < (sz.height / cell).ceil() + 2; row++) {
      for (int col = -1; col < (sz.width / cell).ceil() + 2; col++) {
        final ox = col * cell + (row.isOdd ? cell / 2 : 0.0);
        final oy = row * cell;
        _star8(canvas, Offset(ox, oy.toDouble()), 14, p);
      }
    }
  }

  void _star8(Canvas c, Offset o, double r, Paint p) {
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final a = i * math.pi / 8 - math.pi / 2;
      final d = i.isEven ? r : r * .42;
      i == 0
          ? path.moveTo(o.dx + d * math.cos(a), o.dy + d * math.sin(a))
          : path.lineTo(o.dx + d * math.cos(a), o.dy + d * math.sin(a));
    }
    path.close();
    c.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_) => false;
}
