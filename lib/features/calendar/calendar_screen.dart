import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:deen_connect/services/hijri_date_service.dart';

// ═══════════════════════════════════════════════════════════════════
//  CALENDAR SCREEN — Obsidian Gold Dark Theme
//  Swipeable months, Islamic events, Hijri dates, Friday highlight
// ═══════════════════════════════════════════════════════════════════

class _C {
  static const bg = Color(0xFF080808);
  static const bgCard = Color(0xFF111111);
  static const bgCardUp = Color(0xFF1A1A1A);
  static const gold = Color(0xFFD4A843);
  static const goldLt = Color(0xFFECC96A);
  static const goldDk = Color(0xFFA07C28);
  static const goldBg = Color(0xFF1C1608);
  static const textPr = Color(0xFFF5F0E8);
  static const textSec = Color(0xFFAA9E88);
  static const textMut = Color(0xFF5A5048);
  static const border = Color(0xFF242424);
  static const bdrGold = Color(0xFF3A2E18);
  static const fajr = Color(0xFF5580A8);
  static const asr = Color(0xFF4A9070);
  static const maghrib = Color(0xFFCC6040);
  static const isha = Color(0xFF7060A8);
  static const friday = Color(0xFF4A9070);
}

// ── Islamic events ────────────────────────────────────────────────
const _islamicEvents = {
  '01-05': ('🌙', 'Mawlid an-Nabi', "Prophet Muhammad ﷺ ki Wiladat"),
  '03-21': ('✨', 'Isra wal Miraj', 'Shab-e-Miraj'),
  '04-01': ('🌿', 'Shab-e-Barat', 'Maafi ki Raat'),
  '05-01': ('🌙', 'Ramadan', 'Maah-e-Ramadan ka Aghaaz'),
  '05-30': ('🎉', 'Eid ul Fitr', 'Eid Mubarak!'),
  '08-07': ('🕌', 'Dhul Hijjah', 'Hajj ka Mausam'),
  '08-11': ('📿', 'Youm-e-Arafa', 'Hajj ka Ahem Din'),
  '08-17': ('🎉', 'Eid ul Adha', 'Eid ul Adha Mubarak!'),
  '09-06': ('🌙', 'Muharram', 'Naya Islami Saal'),
  '09-16': ('💔', 'Youm-e-Ashura', 'Muharram 10'),
};

const _hijriMonthsUr = [
  'محرم',
  'صفر',
  'ربیع الاول',
  'ربیع الثانی',
  'جمادی الاول',
  'جمادی الثانی',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذوالقعدہ',
  'ذوالحجہ',
];
const _hijriMonthsEn = [
  'Muharram',
  'Safar',
  "Rabi' al-Awwal",
  "Rabi' al-Thani",
  'Jumada al-Ula',
  'Jumada al-Akhirah',
  'Rajab',
  "Sha'ban",
  'Ramadan',
  'Shawwal',
  "Dhu al-Qi'dah",
  'Dhu al-Hijjah',
];

// ─────────────────────────────────────────────────────────────────
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with TickerProviderStateMixin {
  DateTime _selected = DateTime.now();
  DateTime _viewMonth = DateTime(DateTime.now().year, DateTime.now().month);
  String _hijriToday = '';
  bool _isLoading = true;

  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;
  late final PageController _pageCtrl;

  // page 600 = "today's month" in infinite scroll
  static const _basePage = 600;
  int _currentPage = _basePage;

  @override
  void initState() {
    super.initState();
    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2000))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: .4, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));
    _pageCtrl = PageController(initialPage: _basePage);

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    _loadHijri();
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHijri() async {
    try {
      final h = await HijriDateService.getHijriDate();
      if (mounted) {
        setState(() {
          _hijriToday = h;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _hijriToday = _localHijri(DateTime.now());
          _isLoading = false;
        });
      }
    }
  }

  String _localHijri(DateTime d) =>
      '${d.day} ${_hijriMonthsUr[d.month - 1]} ${d.year - 622} ہجری';

  DateTime _pageToMonth(int page) {
    final now = DateTime.now();
    int m = now.month + (page - _basePage);
    int y = now.year;
    while (m > 12) {
      m -= 12;
      y++;
    }
    while (m < 1) {
      m += 12;
      y--;
    }
    return DateTime(y, m);
  }

  ({String emoji, String title, String sub})? _eventFor(DateTime d) {
    final k =
        '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final e = _islamicEvents[k];
    return e == null ? null : (emoji: e.$1, title: e.$2, sub: e.$3);
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  bool _same(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // ═══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: Column(children: [
        _buildHeader(),
        Expanded(
            child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildCalendarCard()),
            SliverToBoxAdapter(child: _buildSelectedCard()),
            SliverToBoxAdapter(child: _buildEventsThisMonth()),
            SliverToBoxAdapter(child: _buildHijriMonthsCard()),
            const SliverToBoxAdapter(child: SizedBox(height: 50)),
          ],
        )),
      ]),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────
  Widget _buildHeader() => AnimatedBuilder(
        animation: _glow,
        builder: (_, __) => Container(
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF0F0A00),
                    _C.bg,
                    _C.gold.withOpacity(.02 * _glow.value),
                  ]),
              border:
                  const Border(bottom: BorderSide(color: Color(0xFF1E1800)))),
          child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: Column(children: [
                  // Top bar
                  Row(children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: _C.bgCard,
                              border: Border.all(color: _C.border)),
                          child: const Icon(Icons.arrow_back_ios_new_rounded,
                              color: _C.textSec, size: 16)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          const Text('Islamic Calendar',
                              style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: _C.textPr,
                                  letterSpacing: -.4)),
                          Text('اسلامی کیلنڈر',
                              style: TextStyle(
                                  fontFamily: 'AlMajeed',
                                  fontSize: 11,
                                  color: _C.gold.withOpacity(.65),
                                  height: 1.5)),
                        ])),
                    // Today button
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          _selected = DateTime.now();
                          _viewMonth = DateTime(
                              DateTime.now().year, DateTime.now().month);
                          _currentPage = _basePage;
                        });
                        _pageCtrl.animateToPage(_basePage,
                            duration: const Duration(milliseconds: 400),
                            curve: Curves.easeInOutCubic);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: LinearGradient(colors: [
                              _C.gold.withOpacity(.22),
                              _C.gold.withOpacity(.08)
                            ]),
                            border:
                                Border.all(color: _C.gold.withOpacity(.45))),
                        child: const Text('Today',
                            style: TextStyle(
                                color: _C.gold,
                                fontWeight: FontWeight.w800,
                                fontSize: 11)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 14),
                  // Hijri date band
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              _C.gold.withOpacity(.14 * _glow.value),
                              _C.goldBg,
                            ]),
                        border: Border.all(color: _C.gold.withOpacity(.28))),
                    child: Row(children: [
                      Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(colors: [
                                _C.gold.withOpacity(.22 * _glow.value),
                                _C.goldBg
                              ]),
                              border:
                                  Border.all(color: _C.gold.withOpacity(.35))),
                          child: const Center(
                              child:
                                  Text('☪️', style: TextStyle(fontSize: 18)))),
                      const SizedBox(width: 14),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            const Text('Aaj ki Hijri Tarikh',
                                style: TextStyle(
                                    color: _C.textMut,
                                    fontSize: 10,
                                    letterSpacing: .8)),
                            const SizedBox(height: 3),
                            _isLoading
                                ? Container(
                                    height: 14,
                                    width: 160,
                                    decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(4),
                                        color: _C.bgCardUp))
                                : Text(_hijriToday,
                                    style: const TextStyle(
                                        color: _C.goldLt,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700)),
                          ])),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(DateFormat('EEEE').format(DateTime.now()),
                                style: const TextStyle(
                                    color: _C.textMut, fontSize: 10)),
                            Text(DateFormat('dd MMM').format(DateTime.now()),
                                style: const TextStyle(
                                    color: _C.textPr,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900)),
                            Text(DateFormat('yyyy').format(DateTime.now()),
                                style: const TextStyle(
                                    color: _C.textMut, fontSize: 10)),
                          ]),
                    ]),
                  ),
                ]),
              )),
        ),
      );

  // ── CALENDAR CARD ─────────────────────────────────────────────
  Widget _buildCalendarCard() => Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        decoration: BoxDecoration(
            color: _C.bgCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: _C.border),
            boxShadow: [
              const BoxShadow(
                  color: Colors.black, blurRadius: 18, offset: Offset(0, 6)),
              BoxShadow(color: _C.gold.withOpacity(.04), blurRadius: 24),
            ]),
        child: Column(children: [
          // Month nav
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(children: [
              _navBtn(
                  Icons.chevron_left_rounded,
                  () => _pageCtrl.previousPage(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeInOutCubic)),
              Expanded(
                  child: Center(
                      child: Column(children: [
                Text(DateFormat('MMMM yyyy').format(_viewMonth),
                    style: const TextStyle(
                        color: _C.textPr,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.3)),
                const SizedBox(height: 2),
                Text(_hijriMonthsUr[_viewMonth.month - 1],
                    style: TextStyle(
                        fontFamily: 'AlMajeed',
                        fontSize: 13,
                        color: _C.gold.withOpacity(.65))),
              ]))),
              _navBtn(
                  Icons.chevron_right_rounded,
                  () => _pageCtrl.nextPage(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeInOutCubic)),
            ]),
          ),
          // Day labels
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                  .asMap()
                  .entries
                  .map((e) => Expanded(
                        child: Text(e.value,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: .8,
                                color: e.key == 5 ? _C.friday : _C.textMut)),
                      ))
                  .toList(),
            ),
          ),
          // Divider
          Container(
              height: 1,
              color: _C.border,
              margin: const EdgeInsets.symmetric(horizontal: 12)),
          // Month pages
          SizedBox(
            height: 280,
            child: PageView.builder(
              controller: _pageCtrl,
              onPageChanged: (p) => setState(() {
                _currentPage = p;
                _viewMonth = _pageToMonth(p);
              }),
              itemBuilder: (_, p) => _buildGrid(_pageToMonth(p)),
            ),
          ),
          const SizedBox(height: 10),
        ]),
      );

  Widget _navBtn(IconData icon, VoidCallback fn) => GestureDetector(
        onTap: fn,
        child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: _C.bgCardUp,
                border: Border.all(color: _C.border)),
            child: Icon(icon, color: _C.textSec, size: 20)),
      );

  // ── MONTH GRID ────────────────────────────────────────────────
  Widget _buildGrid(DateTime month) {
    final firstDay = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final startOffset = firstDay.weekday % 7; // Sun=0

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7, mainAxisSpacing: 2, crossAxisSpacing: 2),
        itemCount: 42,
        itemBuilder: (_, i) {
          final dayNum = i - startOffset + 1;
          if (dayNum < 1 || dayNum > daysInMonth) {
            return const SizedBox.shrink();
          }
          final d = DateTime(month.year, month.month, dayNum);
          final today = _isToday(d);
          final sel = _same(d, _selected);
          final fri = d.weekday == DateTime.friday;
          final ev = _eventFor(d) != null;

          return GestureDetector(
            onTap: () => setState(() => _selected = d),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: sel
                    ? const LinearGradient(
                        begin: Alignment(-.5, -1),
                        end: Alignment(.5, 1),
                        colors: [_C.goldDk, _C.gold, _C.goldLt])
                    : today
                        ? LinearGradient(colors: [
                            _C.gold.withOpacity(.22),
                            _C.gold.withOpacity(.07)
                          ])
                        : fri
                            ? LinearGradient(colors: [
                                _C.friday.withOpacity(.12),
                                _C.friday.withOpacity(.04)
                              ])
                            : null,
                border: sel
                    ? Border.all(color: _C.goldLt.withOpacity(.4), width: 1.5)
                    : today
                        ? Border.all(color: _C.gold.withOpacity(.55))
                        : fri
                            ? Border.all(color: _C.friday.withOpacity(.25))
                            : null,
                boxShadow: sel
                    ? [
                        BoxShadow(
                            color: _C.gold.withOpacity(.4), blurRadius: 12)
                      ]
                    : null,
              ),
              child: Stack(alignment: Alignment.center, children: [
                Text('$dayNum',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight:
                            sel || today ? FontWeight.w900 : FontWeight.w500,
                        color: sel
                            ? Colors.black
                            : today
                                ? _C.gold
                                : fri
                                    ? _C.friday
                                    : _C.textSec)),
                if (ev && !sel)
                  Positioned(
                      bottom: 3,
                      child: Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _C.maghrib,
                              boxShadow: [
                                BoxShadow(
                                    color: _C.maghrib.withOpacity(.7),
                                    blurRadius: 4)
                              ]))),
              ]),
            ),
          );
        },
      ),
    );
  }

  // ── SELECTED DATE CARD ────────────────────────────────────────
  Widget _buildSelectedCard() {
    final ev = _eventFor(_selected);
    final today = _isToday(_selected);
    final friday = _selected.weekday == DateTime.friday;
    final accent = ev != null
        ? _C.maghrib
        : friday
            ? _C.friday
            : _C.fajr;

    return AnimatedBuilder(
      animation: _glow,
      builder: (_, __) => Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accent.withOpacity(.14 * _glow.value),
                  _C.bgCard,
                ]),
            border: Border.all(
                color: ev != null ? accent.withOpacity(.35) : _C.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Date row
          Row(children: [
            // Gold date box
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: const LinearGradient(
                      begin: Alignment(-.5, -1),
                      end: Alignment(.5, 1),
                      colors: [Color(0xFF2A1C00), Color(0xFF1A1200)]),
                  border: Border.all(color: _C.gold.withOpacity(.4))),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${_selected.day}',
                        style: const TextStyle(
                            color: _C.gold,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1)),
                    Text(DateFormat('MMM').format(_selected),
                        style: const TextStyle(
                            color: _C.textMut, fontSize: 8, letterSpacing: .5)),
                  ]),
            ),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(DateFormat('EEEE').format(_selected),
                      style: const TextStyle(
                          color: _C.textPr,
                          fontSize: 16,
                          fontWeight: FontWeight.w800)),
                  Text(DateFormat('dd MMMM yyyy').format(_selected),
                      style: const TextStyle(color: _C.textSec, fontSize: 11)),
                  const SizedBox(height: 2),
                  Text(_localHijri(_selected),
                      style: TextStyle(
                          fontFamily: 'AlMajeed',
                          fontSize: 10,
                          color: _C.gold.withOpacity(.65),
                          height: 1.5)),
                ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              if (today) _badge('Aaj', _C.asr),
              if (friday && !today) _badge('Jummah', _C.friday),
              if (ev != null) ...[
                const SizedBox(height: 4),
                _badge('EVENT', _C.maghrib),
              ],
            ]),
          ]),

          // Event card
          if (ev != null) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  gradient: LinearGradient(
                      colors: [_C.maghrib.withOpacity(.12), _C.bgCardUp]),
                  border: Border.all(color: _C.maghrib.withOpacity(.35))),
              child: Row(children: [
                Text(ev.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(ev.title,
                          style: const TextStyle(
                              color: _C.textPr,
                              fontWeight: FontWeight.w800,
                              fontSize: 15)),
                      const SizedBox(height: 3),
                      Text(ev.sub,
                          style:
                              const TextStyle(color: _C.textSec, fontSize: 12)),
                    ])),
              ]),
            ),
          ] else if (friday) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: _C.friday.withOpacity(.07),
                  border: Border.all(color: _C.friday.withOpacity(.25))),
              child: Row(children: [
                const Text('🕌', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 10),
                const Expanded(
                    child: Text('Jummah Mubarak!',
                        style: TextStyle(
                            color: _C.friday,
                            fontWeight: FontWeight.w700,
                            fontSize: 13))),
                Text('سورة الکهف پڑھیں',
                    style: TextStyle(
                        fontFamily: 'AlMajeed',
                        fontSize: 11,
                        color: _C.friday.withOpacity(.7))),
              ]),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _badge(String t, Color c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient:
                LinearGradient(colors: [c.withOpacity(.25), c.withOpacity(.1)]),
            border: Border.all(color: c.withOpacity(.45))),
        child: Text(t,
            style: TextStyle(
                color: c,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: .5)),
      );

  // ── EVENTS THIS MONTH ─────────────────────────────────────────
  Widget _buildEventsThisMonth() {
    final dim = DateTime(_viewMonth.year, _viewMonth.month + 1, 0).day;
    final events = <(DateTime, ({String emoji, String title, String sub}))>[];
    for (int d = 1; d <= dim; d++) {
      final date = DateTime(_viewMonth.year, _viewMonth.month, d);
      final ev = _eventFor(date);
      if (ev != null) events.add((date, ev));
    }
    if (events.isEmpty) return const SizedBox(height: 14);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: _C.bgCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _C.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionHeader('Is Mahe ke Waqiyat', '📅'),
        const SizedBox(height: 14),
        ...events.map((e) {
          final ev = e.$2;
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => setState(() => _selected = e.$1),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: _C.bgCardUp,
                    border: Border.all(
                        color: _same(e.$1, _selected)
                            ? _C.gold.withOpacity(.4)
                            : _C.border)),
                child: Row(children: [
                  Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                              colors: [_C.gold.withOpacity(.2), _C.goldBg]),
                          border: Border.all(color: _C.gold.withOpacity(.35))),
                      child: Center(
                          child: Text('${e.$1.day}',
                              style: const TextStyle(
                                  color: _C.gold,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 13)))),
                  const SizedBox(width: 12),
                  Text(ev.emoji, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(ev.title,
                            style: const TextStyle(
                                color: _C.textPr,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                        Text(ev.sub,
                            style: const TextStyle(
                                color: _C.textSec, fontSize: 10)),
                      ])),
                  Text(DateFormat('dd MMM').format(e.$1),
                      style: const TextStyle(color: _C.textMut, fontSize: 10)),
                ]),
              ),
            ),
          );
        }),
      ]),
    );
  }

  // ── HIJRI MONTHS REFERENCE ────────────────────────────────────
  Widget _buildHijriMonthsCard() => Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: _C.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _C.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _sectionHeader('Islami Maheene', '🌙'),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 3.2),
            itemCount: 12,
            itemBuilder: (_, i) {
              final cur = _viewMonth.month == i + 1;
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: cur
                        ? LinearGradient(
                            colors: [_C.gold.withOpacity(.18), _C.goldBg])
                        : null,
                    color: cur ? null : _C.bgCardUp,
                    border: Border.all(
                        color: cur ? _C.gold.withOpacity(.45) : _C.border)),
                child: Row(children: [
                  Text('${i + 1}',
                      style: TextStyle(
                          color: cur ? _C.gold : _C.textMut,
                          fontSize: 10,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                        Text(_hijriMonthsEn[i],
                            style: TextStyle(
                                color: cur ? _C.gold : _C.textSec,
                                fontSize: 10,
                                fontWeight:
                                    cur ? FontWeight.w800 : FontWeight.w500),
                            overflow: TextOverflow.ellipsis),
                        Text(
                          _hijriMonthsUr[i],
                          style: TextStyle(
                              fontFamily: 'Nastaliq',
                              fontSize: 9,
                              color: cur ? _C.goldLt : _C.textMut),
                        ),
                      ])),
                  if (cur)
                    Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _C.gold,
                            boxShadow: [
                              BoxShadow(
                                  color: _C.gold.withOpacity(.6), blurRadius: 6)
                            ])),
                ]),
              );
            },
          ),
        ]),
      );

  Widget _sectionHeader(String title, String emoji) => Row(children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                color: _C.textPr, fontSize: 15, fontWeight: FontWeight.w800)),
        const Spacer(),
        Container(
            width: 28,
            height: 3,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                gradient:
                    const LinearGradient(colors: [_C.goldDk, _C.goldLt]))),
      ]);
}
