import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import 'quran_screen.dart' show SurahMeta, kSurahs, kFontArabic, kFontUrdu;

// ═══════════════════════════════════════════════════════
// AYAH MODEL
// ═══════════════════════════════════════════════════════
class AyahData {
  final int number;
  final String arabic, urdu, english;
  final bool hasSajdah;
  const AyahData(
      {required this.number,
      required this.arabic,
      required this.urdu,
      required this.english,
      this.hasSajdah = false});
}

// ═══════════════════════════════════════════════════════
// WAQF SYMBOLS
// ═══════════════════════════════════════════════════════
const _waqf = [
  ('م', 'وقف لازم', 'رکنا ضروری', 'Must stop'),
  ('ط', 'وقف مطلق', 'کامل وقف', 'Full stop'),
  ('ج', 'وقف جائز', 'رکنا جائز', 'May stop'),
  ('ز', 'وقف مجوز', 'رکنا بہتر', 'Prefer to stop'),
  ('ص', 'وقف مرخص', 'معنی کیلیے وقف', 'Stop for meaning'),
  ('قف', 'وقف', 'یہاں رکیں', 'Stop here'),
  ('لا', 'لا وقف', 'مت رکیں', 'Do not stop'),
  ('ق', 'قیل فیہ', 'اختلاف ہے', 'Difference of opinion'),
  ('سکتہ', 'سکتہ', 'سانس کے بغیر رکنا', 'Pause without breath'),
  ('∴', 'معانقہ', 'دو جگہوں میں سے ایک', 'One of two places'),
  ('ۚ', 'وقف اولیٰ', 'رکنا بہتر', 'Better to stop'),
  ('ۖ', 'وقف ممنوع', 'رکنا منع', 'Do not stop'),
  ('⊙', 'ختم آیت', 'آیت ختم ہوئی', 'End of ayah'),
  ('۞', 'رکوع', 'رکوع کا نشان', 'Ruku marker'),
];

// ═══════════════════════════════════════════════════════
// DATA SERVICE
// ── Your assets loaded first, then API fallback
// ── assets/quran/arabic.json  format: {"1":["text1","text2",...]}
// ── assets/quran/urdu.json    same format
// ── assets/quran/english.json same format
// ── API: api.alquran.cloud/v1/surah/{no}
// ═══════════════════════════════════════════════════════
class QuranDataService {
  static final Map<int, List<AyahData>> _cache = {};

  static Future<List<AyahData>> getSurah(int no) async {
    if (_cache.containsKey(no)) return _cache[no]!;
    final fromAsset = await _fromAssets(no);
    if (fromAsset != null) {
      _cache[no] = fromAsset;
      return fromAsset;
    }
    final fromApi = await _fromApi(no);
    _cache[no] = fromApi;
    return fromApi;
  }

  static Future<List<AyahData>?> _fromAssets(int no) async {
    try {
      final arRaw = await rootBundle.loadString('assets/quran/arabic.json');
      final urRaw = await rootBundle.loadString('assets/quran/urdu.json');
      final enRaw = await rootBundle.loadString('assets/quran/english.json');
      final arMap = jsonDecode(arRaw) as Map<String, dynamic>;
      final urMap = jsonDecode(urRaw) as Map<String, dynamic>;
      final enMap = jsonDecode(enRaw) as Map<String, dynamic>;
      final arList = (arMap['$no'] as List?)?.cast<String>() ?? [];
      final urList = (urMap['$no'] as List?)?.cast<String>() ?? [];
      final enList = (enMap['$no'] as List?)?.cast<String>() ?? [];
      if (arList.isEmpty) return null;
      return List.generate(
          arList.length,
          (i) => AyahData(
              number: i + 1,
              arabic: arList[i],
              urdu: i < urList.length ? urList[i] : '',
              english: i < enList.length ? enList[i] : ''));
    } catch (_) {
      return null;
    }
  }

  static Future<List<AyahData>> _fromApi(int no) async {
    try {
      const base = 'https://api.alquran.cloud/v1/surah';
      final arRes = await http
          .get(Uri.parse('$base/$no/quran-uthmani'))
          .timeout(const Duration(seconds: 12));
      final urRes = await http
          .get(Uri.parse('$base/$no/ur.jalandhry'))
          .timeout(const Duration(seconds: 12));
      final enRes = await http
          .get(Uri.parse('$base/$no/en.sahih'))
          .timeout(const Duration(seconds: 12));
      if (arRes.statusCode != 200) return [];
      final ar = jsonDecode(arRes.body)['data']['ayahs'] as List;
      final ur = urRes.statusCode == 200
          ? jsonDecode(urRes.body)['data']['ayahs'] as List
          : [];
      final en = enRes.statusCode == 200
          ? jsonDecode(enRes.body)['data']['ayahs'] as List
          : [];
      return List.generate(
          ar.length,
          (i) => AyahData(
              number: ar[i]['numberInSurah'] as int,
              arabic: ar[i]['text'] as String,
              urdu: i < ur.length ? ur[i]['text'] as String : '',
              english: i < en.length ? en[i]['text'] as String : '',
              hasSajdah: ar[i]['sajda'] == true ||
                  (ar[i]['sajda'] is Map &&
                      (ar[i]['sajda'] as Map)['recommended'] == true)));
    } catch (_) {
      return [];
    }
  }
}

// ═══════════════════════════════════════════════════════
// QURAN READER SCREEN
// ═══════════════════════════════════════════════════════
class QuranReaderScreen extends StatefulWidget {
  final SurahMeta surah;
  final int startPage;
  const QuranReaderScreen({super.key, required this.surah, this.startPage = 1});
  @override
  State<QuranReaderScreen> createState() => _State();
}

class _State extends State<QuranReaderScreen> with TickerProviderStateMixin {
  List<AyahData> _ayahs = [];
  bool _loading = true, _err = false;

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulse;

  // Settings
  bool _showUrdu = true;
  bool _showEnglish = false;
  double _fontSize = 24.0;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light));
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: .3, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _load();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _err = false;
    });
    try {
      final ayahs = await QuranDataService.getSurah(widget.surah.number);
      if (ayahs.isEmpty) throw Exception();
      if (mounted) {
        setState(() {
          _ayahs = ayahs;
          _loading = false;
        });
      }
      _saveProgress();
    } catch (_) {
      if (mounted) {
        setState(() {
          _err = true;
          _loading = false;
        });
      }
    }
  }

  Future<void> _saveProgress([int ayah = 1]) async {
    try {
      final box = await Hive.openBox('quran_prefs');
      await box.put('last_surah_no', widget.surah.number);
      await box.put('last_surah_name', widget.surah.name);
      await box.put('last_ayah', ayah);
      await box.put('last_page', widget.startPage);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: _loading
          ? _loadingView()
          : _err
              ? _errorView()
              : _readerView(),
    );
  }

  // ── LOADING ───────────────────────────────────────────
  Widget _loadingView() => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppColors.gold.withOpacity(.6 * _pulse.value),
                        width: 1.5)),
                child: Center(
                    child: Text('📖',
                        style: TextStyle(fontSize: 32, shadows: [
                          Shadow(
                              color:
                                  AppColors.gold.withOpacity(.4 * _pulse.value),
                              blurRadius: 20)
                        ]))))),
        const SizedBox(height: 20),
        Text(widget.surah.arabicName,
            style: const TextStyle(
                fontFamily: kFontArabic,
                fontSize: 28,
                color: AppColors.gold,
                height: 1.5)),
        const SizedBox(height: 4),
        Text(widget.surah.name, style: TextStyles.bodyMediumDark),
        const SizedBox(height: 24),
        const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation(AppColors.gold))),
        const SizedBox(height: 10),
        const Text('Loading...',
            style: TextStyle(
                fontFamily: kFontUrdu,
                color: AppColors.darkTextMuted,
                fontSize: 12)),
      ]));

  Widget _errorView() => Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('⚠️', style: TextStyle(fontSize: 44)),
        const SizedBox(height: 14),
        const Text('please wait  ',
            style: TextStyle(
                fontFamily: kFontUrdu,
                color: AppColors.darkTextSecondary,
                fontSize: 14)),
        const SizedBox(height: 6),
        const Text('check your internet connection',
            style: TextStyles.bodySmallDark),
        const SizedBox(height: 20),
        GestureDetector(
            onTap: _load,
            child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                        colors: [AppColors.goldDark, AppColors.gold])),
                child: const Text('Try Again',
                    style: TextStyle(
                        fontFamily: kFontUrdu,
                        color: AppColors.darkBg,
                        fontWeight: FontWeight.w700,
                        fontSize: 14)))),
      ]));

  // ═══ MAIN READER ══════════════════════════════════════
  Widget _readerView() {
    return Column(children: [
      _topBar(),
      Expanded(child: _quranPage()),
      _bottomBar(),
    ]);
  }

  // ── TOP BAR ───────────────────────────────────────────
  Widget _topBar() => Container(
        color: AppColors.darkBg,
        padding: EdgeInsets.fromLTRB(
            16, MediaQuery.of(context).padding.top + 6, 16, 10),
        child: Row(children: [
          _iconBtn(
              Icons.arrow_back_ios_new_rounded, () => Navigator.pop(context)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(widget.surah.name,
                    style: TextStyles.bodyLargeDark
                        .copyWith(fontWeight: FontWeight.w800, fontSize: 15)),
                Row(children: [
                  Text(widget.surah.arabicName,
                      style: const TextStyle(
                          fontFamily: kFontArabic,
                          fontSize: 14,
                          color: AppColors.gold,
                          height: 1.4)),
                  const SizedBox(width: 8),
                  _chip('${widget.surah.totalAyahs} آیات', AppColors.gold),
                  const SizedBox(width: 4),
                  _chip('Juz ${widget.surah.juzStart}', AppColors.fajr),
                ]),
              ])),
          _iconBtn(Icons.help_outline_rounded, _showWaqfGuide),
          const SizedBox(width: 6),
          _iconBtn(Icons.tune_rounded, _showSettings),
        ]),
      );

  // ── QURAN PAGE (single scrollable page like real Quran) ──
  Widget _quranPage() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: AppColors.darkBgCard,
          border: Border.all(color: AppColors.darkBorderGold, width: 1)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(children: [
          // Left border
          CustomPaint(
              painter: BorderPainter(left: true),
              size: const Size(24, double.infinity),
              child: const SizedBox(width: 24, height: double.infinity)),
          // Main content
          Expanded(
              child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverPadding(
                  padding: const EdgeInsets.fromLTRB(10, 16, 10, 16),
                  sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                    (_, i) {
                      if (i == 0) return _pageHeader();
                      if (i == 1 && widget.surah.number != 9) {
                        return _bismillah();
                      }
                      final ayahIdx = i - (widget.surah.number != 9 ? 2 : 1);
                      if (ayahIdx >= _ayahs.length) return null;
                      return _ayahBlock(_ayahs[ayahIdx]);
                    },
                    childCount:
                        _ayahs.length + (widget.surah.number != 9 ? 2 : 1),
                  ))),
            ],
          )),
          // Right border
          CustomPaint(
              painter: BorderPainter(left: false),
              size: const Size(24, double.infinity),
              child: const SizedBox(width: 24, height: double.infinity)),
        ]),
      ),
    );
  }

  Widget _pageHeader() => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(widget.surah.name,
                style: TextStyles.label.copyWith(
                    color: AppColors.gold, fontSize: 10, letterSpacing: .5)),
            Text(widget.surah.meaning,
                style: TextStyles.label
                    .copyWith(color: AppColors.darkTextMuted, fontSize: 9)),
            Text(widget.surah.arabicName,
                style: const TextStyle(
                    fontFamily: kFontArabic,
                    fontSize: 14,
                    color: AppColors.goldLight)),
          ]),
          const SizedBox(height: 8),
          Container(height: .6, color: AppColors.darkBorderGold),
        ]),
      );

  Widget _bismillah() => AnimatedBuilder(
      animation: _pulseCtrl,
      builder: (_, __) => Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: const LinearGradient(
                    begin: Alignment(-1, -.5),
                    end: Alignment(1, .5),
                    colors: [
                      AppColors.darkBgGold,
                      AppColors.darkBgCard,
                      AppColors.darkBgGold
                    ]),
                border: Border.all(color: AppColors.gold.withOpacity(.4)),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.gold.withOpacity(.06 * _pulse.value),
                      blurRadius: 16)
                ]),
            child: Stack(alignment: Alignment.center, children: [
              const Positioned(
                  top: 0,
                  left: 0,
                  child: CustomPaint(
                      painter: _Corner(flip: false), size: Size(22, 22))),
              const Positioned(
                  top: 0,
                  right: 0,
                  child: CustomPaint(
                      painter: _Corner(flip: true), size: Size(22, 22))),
              Text('بِسۡمِ ٱللَّهِ ٱلرَّحۡمَـٰنِ ٱلرَّحِيمِ',
                  style: TextStyle(
                      fontFamily: kFontArabic,
                      fontSize: _fontSize + 2,
                      color: AppColors.gold,
                      height: 2.0,
                      letterSpacing: .3),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl),
            ]),
          ));

  // ── AYAH BLOCK ────────────────────────────────────────
  Widget _ayahBlock(AyahData a) => GestureDetector(
        onLongPress: () => _ayahMenu(a),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            // Ayah number badge + sajdah
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              if (a.hasSajdah) ...[
                Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color: AppColors.asr.withOpacity(.12),
                        border:
                            Border.all(color: AppColors.asr.withOpacity(.5))),
                    child: const Text('سجدہ',
                        style: TextStyle(
                            fontFamily: kFontUrdu,
                            color: AppColors.asr,
                            fontSize: 9))),
              ],
              Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.gold.withOpacity(.4)),
                      color: AppColors.gold.withOpacity(.07)),
                  child: Center(
                      child: Text('${a.number}',
                          style: TextStyles.label
                              .copyWith(color: AppColors.gold, fontSize: 9)))),
            ]),
            const SizedBox(height: 4),
            // Arabic text — AlMajeed font
            Text(a.arabic,
                style: TextStyle(
                    fontFamily: kFontArabic,
                    fontSize: _fontSize,
                    color: AppColors.darkTextPrimary,
                    height: 2.3,
                    letterSpacing: .3),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl),
            // Urdu — Nastaliq font
            if (_showUrdu && a.urdu.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                  padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                  decoration: BoxDecoration(
                      border: Border(
                          right: BorderSide(
                              color: AppColors.gold.withOpacity(.5),
                              width: 2.5))),
                  child: Text(a.urdu,
                      style: const TextStyle(
                          fontFamily: kFontUrdu,
                          fontSize: 15,
                          color: AppColors.darkTextSecondary,
                          height: 1.9),
                      textAlign: TextAlign.right,
                      textDirection: TextDirection.rtl)),
            ],
            // English
            if (_showEnglish && a.english.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(a.english,
                  style: TextStyles.bodySmallDark
                      .copyWith(fontStyle: FontStyle.italic, height: 1.6)),
            ],
            // Separator
            Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(children: [
                  Expanded(
                      child: Container(
                          height: .4, color: AppColors.darkBorderGold)),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('﴾${a.number}﴿',
                          style: const TextStyle(
                              fontFamily: kFontArabic,
                              fontSize: 9,
                              color: AppColors.darkBorderGold))),
                  Expanded(
                      child: Container(
                          height: .4, color: AppColors.darkBorderGold)),
                ])),
          ]),
        ),
      );

  // ── BOTTOM BAR ────────────────────────────────────────
  Widget _bottomBar() => Container(
        color: AppColors.darkBg,
        padding: EdgeInsets.fromLTRB(
            16, 10, 16, MediaQuery.of(context).padding.bottom + 10),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          _toggleBtn(
              'ترجمہ', _showUrdu, () => setState(() => _showUrdu = !_showUrdu)),
          const SizedBox(width: 8),
          _toggleBtn('English', _showEnglish,
              () => setState(() => _showEnglish = !_showEnglish)),
          const SizedBox(width: 8),
          _iconBtn(Icons.remove,
              () => setState(() => _fontSize = math.max(16, _fontSize - 2))),
          Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              child: Text('A',
                  style: TextStyles.bodySmallDark.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w800,
                      fontSize: _fontSize * .5))),
          _iconBtn(Icons.add,
              () => setState(() => _fontSize = math.min(38, _fontSize + 2))),
        ]),
      );

  // ── WAQF GUIDE ────────────────────────────────────────
  void _showWaqfGuide() => showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
          initialChildSize: .8,
          minChildSize: .4,
          maxChildSize: .95,
          builder: (_, ctrl) => Container(
                decoration: BoxDecoration(
                    color: AppColors.darkBgCard,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(26)),
                    border: Border(
                        top: BorderSide(
                            color: AppColors.gold.withOpacity(.5), width: 2))),
                child: Column(children: [
                  Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Container(
                          width: 44,
                          height: 4,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              color: AppColors.darkBorder))),
                  const SizedBox(height: 14),
                  const Text('رموزِ اوقاف',
                      style: TextStyle(
                          fontFamily: kFontArabic,
                          fontSize: 22,
                          color: AppColors.gold)),
                  const Text('Waqf Pause Symbols',
                      style: TextStyles.bodySmallDark),
                  const SizedBox(height: 10),
                  Expanded(
                      child: ListView.separated(
                    controller: ctrl,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _waqf.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: AppColors.darkBorder),
                    itemBuilder: (_, i) {
                      final w = _waqf[i];
                      return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(children: [
                            Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: AppColors.gold.withOpacity(.08),
                                    border: Border.all(
                                        color: AppColors.gold.withOpacity(.4))),
                                child: Center(
                                    child: Text(w.$1,
                                        style: const TextStyle(
                                            fontFamily: kFontArabic,
                                            fontSize: 14,
                                            color: AppColors.gold)))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                  Text(w.$2,
                                      style: const TextStyle(
                                          fontFamily: kFontArabic,
                                          fontSize: 13,
                                          color: Colors.white,
                                          height: 1.3)),
                                  Text(w.$3,
                                      style: const TextStyle(
                                          fontFamily: kFontUrdu,
                                          fontSize: 12,
                                          color: AppColors.darkTextSecondary,
                                          height: 1.4)),
                                  Text(w.$4,
                                      style: TextStyles.bodySmallDark.copyWith(
                                          fontStyle: FontStyle.italic,
                                          fontSize: 9)),
                                ])),
                          ]));
                    },
                  )),
                  Padding(
                      padding: const EdgeInsets.all(16),
                      child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                              height: 48,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(14),
                                  gradient: const LinearGradient(colors: [
                                    AppColors.goldDark,
                                    AppColors.gold
                                  ])),
                              child: const Center(
                                  child: Text('بند کریں',
                                      style: TextStyle(
                                          fontFamily: kFontUrdu,
                                          color: AppColors.darkBg,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14)))))),
                ]),
              )));

  // ── SETTINGS ─────────────────────────────────────────
  void _showSettings() => showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
          builder: (ctx, setLocal) => Container(
                padding: EdgeInsets.fromLTRB(
                    20, 20, 20, MediaQuery.of(ctx).padding.bottom + 20),
                decoration: const BoxDecoration(
                    color: AppColors.darkBgCard,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24)),
                    border: Border(
                        top: BorderSide(
                            color: AppColors.darkBorderGold, width: 1.5))),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          color: AppColors.darkBorder)),
                  const Text('ریڈر سیٹنگز',
                      style: TextStyle(
                          fontFamily: kFontUrdu,
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          height: 1.4)),
                  const SizedBox(height: 18),
                  // Font size
                  Row(children: [
                    const Text('Arabic Font Size',
                        style: TextStyles.bodyMediumDark),
                    const Spacer(),
                    _iconBtn(
                        Icons.remove,
                        () => setLocal(() => setState(
                            () => _fontSize = math.max(16, _fontSize - 2)))),
                    Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text('${_fontSize.toInt()}',
                            style: TextStyles.goldText.copyWith(
                                fontSize: 18, fontWeight: FontWeight.w900))),
                    _iconBtn(
                        Icons.add,
                        () => setLocal(() => setState(
                            () => _fontSize = math.min(40, _fontSize + 2)))),
                  ]),
                  const SizedBox(height: 12),
                  _sRow('اردو ترجمہ دکھائیں', _showUrdu,
                      (v) => setLocal(() => setState(() => _showUrdu = v))),
                  _sRow('English Translation', _showEnglish,
                      (v) => setLocal(() => setState(() => _showEnglish = v))),
                  const SizedBox(height: 16),
                  // Word-by-word info
                  Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.darkBgCardUp,
                          border: Border.all(color: AppColors.darkBorderGold)),
                      child: Row(children: [
                        const Text('🔗', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text('Word-by-Word',
                                  style: TextStyles.bodyMediumDark
                                      .copyWith(fontWeight: FontWeight.w700)),
                              Text('quranwbw.com/${widget.surah.number}',
                                  style: TextStyles.bodySmallDark
                                      .copyWith(color: AppColors.gold)),
                            ])),
                      ])),
                ]),
              )));

  // ── AYAH MENU ─────────────────────────────────────────
  void _ayahMenu(AyahData a) => showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
            padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(context).padding.bottom + 20),
            decoration: const BoxDecoration(
                color: AppColors.darkBgCard,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                border: Border(
                    top: BorderSide(
                        color: AppColors.darkBorderGold, width: 1.5))),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: AppColors.darkBorder)),
              Text('آیت نمبر ${a.number}',
                  style: const TextStyle(
                      fontFamily: kFontUrdu,
                      color: AppColors.gold,
                      fontSize: 14,
                      height: 1.4)),
              const SizedBox(height: 14),
              ...[
                (
                  Icons.copy_rounded,
                  'عربی متن کاپی کریں',
                  () {
                    Clipboard.setData(ClipboardData(text: a.arabic));
                    Navigator.pop(context);
                  }
                ),
                (
                  Icons.copy_all_rounded,
                  'عربی + اردو کاپی کریں',
                  () {
                    Clipboard.setData(
                        ClipboardData(text: '${a.arabic}\n${a.urdu}'));
                    Navigator.pop(context);
                  }
                ),
                (
                  Icons.bookmark_add_outlined,
                  'بک مارک کریں',
                  () {
                    Navigator.pop(context);
                    _saveProgress(a.number);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: const Text('بک مارک محفوظ ہو گیا',
                            style: TextStyle(fontFamily: kFontUrdu)),
                        backgroundColor: AppColors.darkBgCardUp,
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.all(16)));
                  }
                ),
              ].map((m) => GestureDetector(
                  onTap: m.$3,
                  child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 13),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: AppColors.darkBgCardUp,
                          border: Border.all(color: AppColors.darkBorder)),
                      child: Row(children: [
                        Icon(m.$1, size: 18, color: AppColors.gold),
                        const SizedBox(width: 12),
                        Text(m.$2,
                            style: const TextStyle(
                                fontFamily: kFontUrdu,
                                color: Colors.white,
                                fontSize: 13,
                                height: 1.4)),
                      ])))),
            ]),
          ));

  // ── HELPERS ───────────────────────────────────────────
  Widget _iconBtn(IconData ic, VoidCallback fn) => GestureDetector(
      onTap: fn,
      child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.darkBgCard,
              border: Border.all(color: AppColors.darkBorder)),
          child: Icon(ic, size: 16, color: AppColors.darkTextSecondary)));

  Widget _toggleBtn(String lbl, bool active, VoidCallback fn) =>
      GestureDetector(
          onTap: fn,
          child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: active
                      ? const LinearGradient(
                          colors: [AppColors.goldDark, AppColors.gold])
                      : null,
                  color: active ? null : AppColors.darkBgCard,
                  border: Border.all(
                      color: active ? AppColors.gold : AppColors.darkBorder)),
              child: Text(lbl,
                  style: TextStyle(
                      fontFamily: kFontUrdu,
                      fontSize: 12,
                      height: 1.4,
                      color: active
                          ? AppColors.darkBg
                          : AppColors.darkTextMuted))));

  Widget _chip(String t, Color c) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: c.withOpacity(.1),
          border: Border.all(color: c.withOpacity(.3))),
      child: Text(t, style: TextStyles.label.copyWith(color: c, fontSize: 8)));

  Widget _sRow(String lbl, bool val, ValueChanged<bool> fn) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Text(lbl, style: TextStyles.bodyMediumDark),
        const Spacer(),
        GestureDetector(
            onTap: () => fn(!val),
            child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 44,
                height: 24,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: val ? AppColors.gold : AppColors.darkBorder),
                child: AnimatedAlign(
                    duration: const Duration(milliseconds: 220),
                    alignment:
                        val ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                        width: 18,
                        height: 18,
                        decoration: const BoxDecoration(
                            shape: BoxShape.circle, color: Colors.white))))),
      ]));
}

// ═══════════════════════════════════════════════════════
// PAINTERS
// ═══════════════════════════════════════════════════════

// Islamic side border with elegant geometric pattern
class BorderPainter extends CustomPainter {
  final bool left;

  BorderPainter({required this.left});

  @override
  void paint(Canvas canvas, Size sz) {
    // Background
    canvas.drawRect(Rect.fromLTWH(0, 0, sz.width, sz.height),
        Paint()..color = const Color(0xFF0C0801));

    final gold = Paint()
      ..color = AppColors.gold.withOpacity(.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .8;
    final faint = Paint()
      ..color = AppColors.gold.withOpacity(.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .4;
    final dot = Paint()
      ..color = AppColors.gold.withOpacity(.45)
      ..style = PaintingStyle.fill;

    final cx = sz.width / 2;

    // Outer edge line
    final double ox = left ? sz.width - 1.5 : 1.5;
    canvas.drawLine(Offset(ox, 0), Offset(ox, sz.height), gold);

    // Inner subtle line
    final double ix = left ? sz.width - 6 : 6;
    canvas.drawLine(Offset(ix, 0), Offset(ix, sz.height), faint);

    // Repeating star pattern
    const cell = 56.0;
    final count = (sz.height / cell).ceil() + 2;
    for (int i = -1; i < count; i++) {
      final cy = i * cell + cell / 2;
      _drawStar8(canvas, Offset(cx, cy), 8.5, faint);
      // Diamond separator
      if (i >= 0 && i < count - 1) {
        final dy = cy + cell / 2;
        _drawDiamond(canvas, Offset(cx, dy), 3.5, dot);
      }
    }

    // Top ornament
    _drawFloral(canvas, Offset(cx, 24), 10, gold, dot);
    // Bottom ornament
    _drawFloral(canvas, Offset(cx, sz.height - 24), 10, gold, dot);
  }

  void _drawStar8(Canvas c, Offset o, double r, Paint p) {
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final a = (i * math.pi / 8) - math.pi / 2;
      final rad = i.isEven ? r : r * .42;
      i == 0
          ? path.moveTo(o.dx + rad * math.cos(a), o.dy + rad * math.sin(a))
          : path.lineTo(o.dx + rad * math.cos(a), o.dy + rad * math.sin(a));
    }
    path.close();
    c.drawPath(path, p);
  }

  void _drawDiamond(Canvas c, Offset o, double r, Paint p) {
    c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - r)
          ..lineTo(o.dx + r * .6, o.dy)
          ..lineTo(o.dx, o.dy + r)
          ..lineTo(o.dx - r * .6, o.dy)
          ..close(),
        p);
  }

  void _drawFloral(Canvas c, Offset o, double r, Paint stroke, Paint fill) {
    for (int i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      final px = o.dx + r * math.cos(a);
      final py = o.dy + r * math.sin(a);
      c.drawCircle(Offset(px, py), r * .25,
          fill..color = AppColors.gold.withOpacity(.35));
    }
    c.drawCircle(o, r * .3, fill..color = AppColors.gold.withOpacity(.55));
    _drawStar8(c, o, r * .85, stroke);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _Corner extends CustomPainter {
  final bool flip;
  const _Corner({required this.flip});
  @override
  void paint(Canvas canvas, Size sz) {
    final p = Paint()
      ..color = AppColors.gold.withOpacity(.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .9;
    if (flip) {
      canvas.save();
      canvas.translate(sz.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawLine(const Offset(3, 3), const Offset(18, 3), p);
    canvas.drawLine(const Offset(3, 3), const Offset(3, 18), p);
    canvas.drawCircle(const Offset(3, 3), 2.5,
        Paint()..color = AppColors.gold.withOpacity(.6));
    if (flip) canvas.restore();
  }

  @override
  bool shouldRepaint(_) => false;
}
