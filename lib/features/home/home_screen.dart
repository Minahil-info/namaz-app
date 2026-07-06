import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/theme/text_styles.dart';
import '../../data/models/tasbeeh_model.dart';

import '../prayer_times/prayer_times_screen.dart';
import '../qibla/qibla_screen.dart';
import '../quran/quran_screen.dart';
import '../duas/duas_screen.dart';
import '../tracker/tracker_screen.dart';
import '../settings/settings_screen.dart';
import '../notifications/notifications_screen.dart';
import '../tasbeeh/tasbeeh_dashboard.dart';
import '../tasbeeh/add_tasbeeh_screen.dart';
import '../tasbeeh/tasbeeh_screen.dart';
import '../calendar/calendar_screen.dart';
import '../../presentation/screens/hadith_category_screen.dart';
import '../names/allah_names_screen.dart';

import '../../services/location_service.dart';
import '../../services/weather_service.dart';
import '../../services/hijri_date_service.dart';
import '../../services/prayer_service.dart';
import '../../services/user_stats_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// COLOR TOKENS
// ─────────────────────────────────────────────────────────────────────────────
class _C {
  static const bg = Color(0xFF080808);
  static const bgCard = Color(0xFF111111);
  static const bgCardUp = Color(0xFF1A1A1A);
  static const bgSurf = Color(0xFF222222);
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
  static const dhuhr = Color(0xFFD4A843);
  static const asr = Color(0xFF4A9070);
  static const maghrib = Color(0xFFCC6040);
  static const isha = Color(0xFF7060A8);
  static const tahajjud = Color(0xFF3A4A70);
}

// ─────────────────────────────────────────────────────────────────────────────
// PRAYER TIME MODEL
// ─────────────────────────────────────────────────────────────────────────────
class _PrayerTime {
  final String name, timeStr, emoji;
  final Color color;
  bool isNext = false;
  bool isPassed = false;
  DateTime? parsedTime;
  _PrayerTime(this.name, this.timeStr, this.color, this.emoji);
}

class _QuickItem {
  final String label, emoji;
  final Color color, color2;
  final VoidCallback onTap;
  const _QuickItem(this.label, this.emoji, this.color, this.color2, this.onTap);
}

// ─────────────────────────────────────────────────────────────────────────────
// MESSAGES OF THE DAY — 36 messages, English + Urdu
// ─────────────────────────────────────────────────────────────────────────────
const _messages = [
  (
    en: 'Whoever treads a path in search of knowledge, Allah will make easy for him the path to Paradise.',
    ur: 'جو شخص علم حاصل کرنے کے لیے راستہ چلتا ہے، اللہ اس کے لیے جنت کا راستہ آسان کر دیتا ہے۔',
    ref: 'Sahih Muslim',
    type: 'Hadith'
  ),
  (
    en: 'Indeed, with hardship comes ease.',
    ur: 'بے شک ہر تکلیف کے ساتھ آسانی ہے۔',
    ref: 'Al-Quran 94:6',
    type: 'Quran'
  ),
  (
    en: 'The best of you are those who are best to their families.',
    ur: 'تم میں سے بہترین وہ ہے جو اپنے گھر والوں کے ساتھ بہترین سلوک کرے۔',
    ref: 'Sunan Tirmidhi',
    type: 'Hadith'
  ),
  (
    en: 'Make things easy and do not make them difficult.',
    ur: 'آسانی پیدا کرو اور مشکل مت بناؤ۔',
    ref: 'Sahih Bukhari',
    type: 'Hadith'
  ),
  (
    en: 'The strong person is not one who wrestles others down. The strong person is one who controls himself when angry.',
    ur: 'طاقتور وہ نہیں جو لوگوں کو پچھاڑ دے، طاقتور وہ ہے جو غصے میں خود پر قابو رکھے۔',
    ref: 'Sahih Bukhari 6114',
    type: 'Hadith'
  ),
  (
    en: 'Do not be angry. Do not be angry. Do not be angry.',
    ur: 'غصہ مت کرو۔ غصہ مت کرو۔ غصہ مت کرو۔',
    ref: 'Sahih Bukhari 6116',
    type: 'Hadith'
  ),
  (
    en: 'And He is with you wherever you are.',
    ur: 'اور وہ تمہارے ساتھ ہے جہاں بھی تم ہو۔',
    ref: 'Al-Quran 57:4',
    type: 'Quran'
  ),
  (
    en: 'Verily, Allah does not look at your faces or wealth, but He looks at your hearts and deeds.',
    ur: 'بے شک اللہ تمہارے چہروں یا مالوں کو نہیں دیکھتا، بلکہ وہ تمہارے دلوں اور اعمال کو دیکھتا ہے۔',
    ref: 'Sahih Muslim 2564',
    type: 'Hadith'
  ),
  (
    en: 'Smiling at your brother is an act of charity.',
    ur: 'اپنے بھائی کے لیے مسکرانا صدقہ ہے۔',
    ref: 'Sunan Tirmidhi 1956',
    type: 'Hadith'
  ),
  (
    en: 'Verily, after every difficulty there is relief.',
    ur: 'بے شک ہر مشکل کے بعد آسانی ہے۔',
    ref: 'Al-Quran 94:5',
    type: 'Quran'
  ),
  (
    en: 'The most beloved of deeds to Allah are those done consistently, even if they are small.',
    ur: 'اللہ کو سب سے محبوب وہ عمل ہے جو ہمیشہ کیا جائے، چاہے تھوڑا ہی ہو۔',
    ref: 'Sahih Bukhari 6464',
    type: 'Hadith'
  ),
  (
    en: 'And seek help through patience and prayer.',
    ur: 'اور صبر اور نماز کے ذریعے مدد مانگو۔',
    ref: 'Al-Quran 2:45',
    type: 'Quran'
  ),
  (
    en: 'None of you truly believes until he loves for his brother what he loves for himself.',
    ur: 'تم میں سے کوئی مومن نہیں ہو سکتا جب تک وہ اپنے بھائی کے لیے وہ نہ چاہے جو اپنے لیے چاہتا ہے۔',
    ref: 'Sahih Bukhari 13',
    type: 'Hadith'
  ),
  (
    en: 'Allah does not burden a soul beyond that it can bear.',
    ur: 'اللہ کسی جان کو اس کی طاقت سے زیادہ بوجھ نہیں دیتا۔',
    ref: 'Al-Quran 2:286',
    type: 'Quran'
  ),
  (
    en: 'Be in this world as if you are a stranger or a traveller.',
    ur: 'دنیا میں ایسے رہو جیسے کوئی مسافر یا اجنبی ہو۔',
    ref: 'Sahih Bukhari 6416',
    type: 'Hadith'
  ),
  (
    en: 'The whole world is a provision, and the best provision of the world is a righteous woman.',
    ur: 'پوری دنیا ایک فائدہ ہے اور دنیا کا بہترین فائدہ نیک عورت ہے۔',
    ref: 'Sahih Muslim 1467',
    type: 'Hadith'
  ),
  (
    en: 'Whoever believes in Allah and the Last Day should say what is good or remain silent.',
    ur: 'جو اللہ اور آخرت کے دن پر ایمان رکھتا ہو وہ اچھی بات کہے یا خاموش رہے۔',
    ref: 'Sahih Bukhari 6018',
    type: 'Hadith'
  ),
  (
    en: 'Indeed, the most honored of you in the sight of Allah is the most righteous of you.',
    ur: 'بے شک اللہ کے نزدیک تم میں سب سے معزز وہ ہے جو سب سے زیادہ پرہیزگار ہو۔',
    ref: 'Al-Quran 49:13',
    type: 'Quran'
  ),
  (
    en: 'The example of a good friend and a bad friend is like that of a seller of musk and a blacksmith.',
    ur: 'اچھے دوست اور برے دوست کی مثال ویسی ہے جیسے کستوری بیچنے والے اور لوہار کی۔',
    ref: 'Sahih Bukhari 2101',
    type: 'Hadith'
  ),
  (
    en: 'And remember Allah much that you may be successful.',
    ur: 'اور اللہ کو کثرت سے یاد کرو تاکہ تم کامیاب ہو جاؤ۔',
    ref: 'Al-Quran 62:10',
    type: 'Quran'
  ),
  (
    en: 'Do not envy one another, do not hate one another, and be brothers, O servants of Allah.',
    ur: 'ایک دوسرے سے حسد نہ کرو، ایک دوسرے سے نفرت نہ کرو، اور بھائی بھائی بن جاؤ۔',
    ref: 'Sahih Muslim 2559',
    type: 'Hadith'
  ),
  (
    en: 'Verily, with Allah rests the knowledge of the Hour.',
    ur: 'بے شک اللہ ہی کے پاس قیامت کا علم ہے۔',
    ref: 'Al-Quran 31:34',
    type: 'Quran'
  ),
  (
    en: 'The pen has been lifted and the ink has dried.',
    ur: 'قلم اٹھا لیا گیا ہے اور روشنائی خشک ہو گئی ہے۔',
    ref: 'Sunan Tirmidhi 2516',
    type: 'Hadith'
  ),
  (
    en: 'Kindness is a mark of faith, and whoever is not kind has no faith.',
    ur: 'نرمی ایمان کی نشانی ہے، اور جو نرمی نہ کرے اس کا ایمان نہیں۔',
    ref: 'Sahih Muslim 74',
    type: 'Hadith'
  ),
  (
    en: 'If you are grateful, I will surely increase you in favor.',
    ur: 'اگر تم شکر کرو گے تو میں تمہیں یقیناً اور زیادہ دوں گا۔',
    ref: 'Al-Quran 14:7',
    type: 'Quran'
  ),
  (
    en: 'Whoever removes a worldly hardship from a believer, Allah will remove from him one of the hardships of the Day of Resurrection.',
    ur: 'جو کوئی مومن سے کوئی دنیاوی تکلیف دور کرے، اللہ اس سے قیامت کی تکلیفوں میں سے ایک تکلیف دور کر دے گا۔',
    ref: 'Sahih Muslim 2699',
    type: 'Hadith'
  ),
  (
    en: 'Indeed, prayer prevents immorality and wrongdoing.',
    ur: 'بے شک نماز بے حیائی اور برائی سے روکتی ہے۔',
    ref: 'Al-Quran 29:45',
    type: 'Quran'
  ),
  (
    en: 'The most complete of the believers in faith are those with the best character.',
    ur: 'مومنوں میں ایمان کے اعتبار سے سب سے کامل وہ ہے جس کے اخلاق سب سے اچھے ہوں۔',
    ref: 'Abu Dawud 4682',
    type: 'Hadith'
  ),
  (
    en: 'And put your trust in Allah, and sufficient is Allah as Disposer of affairs.',
    ur: 'اور اللہ پر بھروسہ رکھو، اور اللہ کارساز کے طور پر کافی ہے۔',
    ref: 'Al-Quran 33:3',
    type: 'Quran'
  ),
  (
    en: 'The greatest jihad is to battle your own soul, to fight the evil within yourself.',
    ur: 'سب سے بڑا جہاد اپنے نفس سے لڑنا ہے، اپنے اندر کی برائی سے لڑنا۔',
    ref: 'Al-Ghazali',
    type: 'Quote'
  ),
  (
    en: 'Speak good or remain silent, for indeed the tongue is the cause of many evils.',
    ur: 'اچھی بات کہو یا خاموش رہو، کیونکہ زبان بہت سی برائیوں کی جڑ ہے۔',
    ref: 'Sahih Bukhari 6018',
    type: 'Hadith'
  ),
  (
    en: 'Your Lord has not forsaken you, nor has He become displeased.',
    ur: 'آپ کے رب نے آپ کو نہیں چھوڑا اور نہ ہی ناراض ہوا۔',
    ref: 'Al-Quran 93:3',
    type: 'Quran'
  ),
  (
    en: 'The cure for ignorance is to question.',
    ur: 'جہالت کا علاج سوال کرنا ہے۔',
    ref: 'Abu Dawud 336',
    type: 'Hadith'
  ),
  (
    en: 'Give charity without delay, for it stands in the way of calamity.',
    ur: 'بغیر دیر کیے صدقہ دو، کیونکہ یہ مصیبت کا راستہ روکتا ہے۔',
    ref: 'Tirmidhi 1887',
    type: 'Hadith'
  ),
  (
    en: 'Verily, My mercy has preceded My wrath.',
    ur: 'بے شک میری رحمت میرے غضب پر سبقت لے گئی ہے۔',
    ref: 'Sahih Bukhari 7422',
    type: 'Hadith Qudsi'
  ),
  (
    en: 'The worldly life is nothing but amusement and diversion; and the home of the Hereafter is best.',
    ur: 'دنیاوی زندگی تو بس کھیل تماشا ہے؛ اور آخرت کا گھر ہی بہترین ہے۔',
    ref: 'Al-Quran 6:32',
    type: 'Quran'
  ),
];

// ─────────────────────────────────────────────────────────────────────────────
// WORLD CITIES DATA — grouped by country for city picker
// ─────────────────────────────────────────────────────────────────────────────
const _worldCities = {
  '🇵🇰 Pakistan': [
    'Karachi',
    'Lahore',
    'Islamabad',
    'Rawalpindi',
    'Faisalabad',
    'Multan',
    'Peshawar',
    'Quetta',
    'Sialkot',
    'Gujranwala',
    'Hyderabad',
    'Bahawalpur',
    'Sargodha',
    'Abbottabad',
    'Sukkur',
  ],
  '🇸🇦 Saudi Arabia': [
    'Makkah',
    'Madinah',
    'Riyadh',
    'Jeddah',
    'Dammam',
    'Tabuk',
    'Taif',
    'Abha',
    'Khobar',
    'Jubail',
  ],
  '🇦🇪 UAE': [
    'Dubai',
    'Abu Dhabi',
    'Sharjah',
    'Ajman',
    'Ras Al Khaimah',
    'Al Ain',
    'Fujairah',
    'Umm Al Quwain',
  ],
  '🇮🇳 India': [
    'New Delhi',
    'Mumbai',
    'Hyderabad',
    'Bengaluru',
    'Chennai',
    'Kolkata',
    'Lucknow',
    'Jaipur',
    'Ahmedabad',
    'Surat',
    'Aligarh',
    'Agra',
    'Bhopal',
    'Patna',
    'Nagpur',
  ],
  '🇧🇩 Bangladesh': [
    'Dhaka',
    'Chittagong',
    'Sylhet',
    'Rajshahi',
    'Khulna',
    'Barishal',
    'Mymensingh',
    'Comilla',
  ],
  '🇹🇷 Turkey': [
    'Istanbul',
    'Ankara',
    'Izmir',
    'Bursa',
    'Antalya',
    'Konya',
    'Adana',
    'Gaziantep',
    'Trabzon',
  ],
  '🇬🇧 UK': [
    'London',
    'Birmingham',
    'Manchester',
    'Bradford',
    'Leeds',
    'Leicester',
    'Glasgow',
    'Edinburgh',
    'Sheffield',
    'Liverpool',
  ],
  '🇺🇸 USA': [
    'New York',
    'Los Angeles',
    'Chicago',
    'Houston',
    'Phoenix',
    'Philadelphia',
    'San Antonio',
    'San Diego',
    'Dallas',
    'Detroit',
    'Dearborn',
    'Jersey City',
    'Minneapolis',
    'Seattle',
    'Washington DC',
  ],
  '🇨🇦 Canada': [
    'Toronto',
    'Vancouver',
    'Montreal',
    'Ottawa',
    'Calgary',
    'Edmonton',
    'Mississauga',
    'Brampton',
    'Scarborough',
    'Winnipeg',
  ],
  '🇲🇾 Malaysia': [
    'Kuala Lumpur',
    'George Town',
    'Johor Bahru',
    'Ipoh',
    'Kota Kinabalu',
    'Kuching',
    'Shah Alam',
    'Petaling Jaya',
  ],
  '🇮🇩 Indonesia': [
    'Jakarta',
    'Surabaya',
    'Bandung',
    'Medan',
    'Semarang',
    'Makassar',
    'Yogyakarta',
    'Palembang',
    'Tangerang',
    'Depok',
  ],
  '🇪🇬 Egypt': [
    'Cairo',
    'Alexandria',
    'Giza',
    'Shubra El Kheima',
    'Port Said',
    'Suez',
    'Luxor',
    'Aswan',
    'Hurghada',
    'Tanta',
  ],
  '🇮🇷 Iran': [
    'Tehran',
    'Mashhad',
    'Isfahan',
    'Karaj',
    'Tabriz',
    'Shiraz',
    'Ahvaz',
    'Qom',
    'Kerman',
  ],
  '🇩🇪 Germany': [
    'Berlin',
    'Hamburg',
    'Munich',
    'Cologne',
    'Frankfurt',
    'Stuttgart',
    'Düsseldorf',
    'Dortmund',
    'Leipzig',
  ],
  '🇫🇷 France': [
    'Paris',
    'Marseille',
    'Lyon',
    'Toulouse',
    'Nice',
    'Nantes',
    'Strasbourg',
    'Montpellier',
  ],
  '🇶🇦 Qatar': ['Doha', 'Al Wakra', 'Al Rayyan', 'Al Khor'],
  '🇰🇼 Kuwait': ['Kuwait City', 'Hawalli', 'Salmiya', 'Jahra'],
  '🇯🇴 Jordan': ['Amman', 'Zarqa', 'Irbid', 'Aqaba'],
  '🇲🇦 Morocco': ['Casablanca', 'Rabat', 'Fes', 'Marrakech', 'Agadir'],
  '🇳🇬 Nigeria': ['Lagos', 'Kano', 'Ibadan', 'Abuja', 'Kaduna', 'Zaria'],
  '🇦🇺 Australia': [
    'Sydney',
    'Melbourne',
    'Brisbane',
    'Perth',
    'Adelaide',
    'Canberra'
  ],
};

// ─────────────────────────────────────────────────────────────────────────────
// HOME SCREEN — Navigation shell with drawer
// ─────────────────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  final _screens = const [
    HomeDashboard(),
    PrayerTimesScreen(),
    QiblaScreen(),
    QuranScreen(),
    DuasScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF080808),
    ));
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _C.bg,
      extendBody: true,
      drawer: _buildSideDrawer(context),
      body: IndexedStack(index: _idx, children: _screens),
      bottomNavigationBar: _BottomNav(
        selectedIndex: _idx,
        onTap: (i) => setState(() => _idx = i),
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
      ),
    );
  }

  // ── Side Drawer ─────────────────────────────────────────────
  Widget _buildSideDrawer(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'Muslim';
    final email = user?.email ?? 'Not signed in';
    final initials = name.isNotEmpty ? name[0].toUpperCase() : 'M';

    return Drawer(
      backgroundColor: _C.bgCard,
      child: SafeArea(
        child: Column(children: [
          // ── Profile header ─────────────────────────────────
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _C.gold.withOpacity(.18),
                      const Color(0xFF1C1200),
                    ]),
                border: Border.all(color: _C.gold.withOpacity(.35))),
            child: Row(children: [
              // Avatar
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const RadialGradient(
                        colors: [Color(0xFF3A2800), Color(0xFF1A1200)]),
                    border: Border.all(color: _C.gold, width: 2)),
                child: Center(
                    child: Text(initials,
                        style: const TextStyle(
                            fontSize: 22,
                            color: _C.gold,
                            fontWeight: FontWeight.w900))),
              ),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(name,
                        style: TextStyles.bodyMediumDark.copyWith(
                            fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 3),
                    Text(email,
                        style: TextStyles.label
                            .copyWith(color: _C.textMut, fontSize: 10)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Text('☪️', style: TextStyle(fontSize: 11)),
                      const SizedBox(width: 4),
                      Text('Bismillah ir Rahman ir Raheem',
                          style: TextStyles.label.copyWith(
                              color: _C.gold,
                              fontSize: 8,
                              fontStyle: FontStyle.italic)),
                    ]),
                  ])),
            ]),
          ),

          // ── Navigation items ────────────────────────────────
          Expanded(
              child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              _drawerItem('🏠', 'Home', () {
                Navigator.pop(context);
              }),
              _drawerItem('📊', 'Tracker', () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const TrackerScreen()));
              }),
              _drawerItem('🔔', 'Notifications', () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NotificationsScreen()));
              }),
              _drawerItem('⚙️', 'Settings', () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()));
              }),
              const Divider(color: Color(0xFF242424), height: 28),
              _drawerItem('📅', 'Islamic Calendar', () {
                Navigator.pop(context);
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const CalendarScreen()));
              }),
              _drawerItem('💡', 'Hadith Library', () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const HadithCategoryScreen()));
              }),
              _drawerItem('✨', '99 Names of Allah', () {
                Navigator.pop(context);
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AllahNamesScreen()));
              }),
              const Divider(color: Color(0xFF242424), height: 28),

              // ── About section ─────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: _C.bgCardUp,
                    border: Border.all(color: _C.border)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Text('🕌', style: TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text('Deen Connect',
                            style: TextStyles.bodySmallDark.copyWith(
                                color: _C.gold, fontWeight: FontWeight.w800)),
                      ]),
                      const SizedBox(height: 8),
                      Text('Version 1.0.0',
                          style: TextStyles.label
                              .copyWith(color: _C.textMut, fontSize: 9)),
                      const SizedBox(height: 6),
                      Text(
                          'Musalmano ka digital saathi — namaz, quran, duas, tasbeeh, qibla aur zyada.',
                          style: TextStyles.label.copyWith(
                              color: _C.textSec, fontSize: 9, height: 1.5)),
                      const SizedBox(height: 10),
                      Center(
                          child: Text('Made with 🤍 for the Ummah',
                              style: TextStyles.label
                                  .copyWith(color: _C.textMut, fontSize: 9))),
                    ]),
              ),
              const SizedBox(height: 20),
            ],
          )),
        ]),
      ),
    );
  }

  Widget _drawerItem(String emoji, String label, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          margin: const EdgeInsets.only(bottom: 4),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Colors.transparent),
          child: Row(children: [
            Text(emoji, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: 14),
            Text(label,
                style: TextStyles.bodySmallDark
                    .copyWith(fontWeight: FontWeight.w600)),
            const Spacer(),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 12, color: _C.textMut.withOpacity(.5)),
          ]),
        ),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// BOTTOM NAV — 3D Colorful icons
// ─────────────────────────────────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onMenuTap;
  const _BottomNav({
    required this.selectedIndex,
    required this.onTap,
    required this.onMenuTap,
  });

  // (label, emoji, activeGrad, activeGlow)
  // (label, emoji, gradStart, gradEnd, glow)
  static const _items = [
    ('Home', '🏠', Color(0xFFD4A843), Color(0xFFA07C28), Color(0xFFD4A843)),
    ('Namaz', '🕌', Color(0xFF5580A8), Color(0xFF3A5A7A), Color(0xFF5580A8)),
    ('Qibla', '🧭', Color(0xFF4A9070), Color(0xFF2E6050), Color(0xFF4A9070)),
    ('Quran', '📖', Color(0xFF7060A8), Color(0xFF4A3A78), Color(0xFF7060A8)),
    ('Duas', '🤲', Color(0xFFCC6040), Color(0xFF8A3A20), Color(0xFFCC6040)),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Container(
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottom + 12),
      height: 68,
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(.7),
              blurRadius: 30,
              offset: const Offset(0, 10)),
          BoxShadow(color: _C.gold.withOpacity(.07), blurRadius: 20),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_items.length, (i) {
          final active = selectedIndex == i;
          final item = _items[i];
          return GestureDetector(
            onTap: () => onTap(i),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOutCubic,
              padding: EdgeInsets.symmetric(
                  horizontal: active ? 16 : 10, vertical: 8),
              decoration: active
                  ? BoxDecoration(
                      gradient: LinearGradient(colors: [item.$3, item.$4]),
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                            color: item.$5.withOpacity(.45),
                            blurRadius: 16,
                            offset: const Offset(0, 3))
                      ],
                    )
                  : null,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                // 3D icon box (inactive) or emoji on active
                if (!active)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: LinearGradient(
                            begin: const Alignment(-.5, -1),
                            end: const Alignment(.5, 1),
                            colors: [
                              item.$5.withOpacity(.18),
                              item.$5.withOpacity(.05),
                            ]),
                        border: Border.all(
                            color: item.$5.withOpacity(.25), width: .8),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(.4),
                              blurRadius: 6,
                              offset: const Offset(1, 2)),
                          BoxShadow(
                              color: item.$5.withOpacity(.1), blurRadius: 8),
                        ]),
                    child: Center(
                        child: Text(item.$2,
                            style: const TextStyle(fontSize: 15))),
                  )
                else
                  Text(item.$2, style: const TextStyle(fontSize: 18)),
                if (active) ...[
                  const SizedBox(width: 7),
                  Text(item.$1,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w800)),
                ],
              ]),
            ),
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// HOME DASHBOARD
// ─────────────────────────────────────────────────────────────────────────────
class HomeDashboard extends StatefulWidget {
  const HomeDashboard({super.key});
  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard>
    with TickerProviderStateMixin {
  // ── Controllers ───────────────────────────────────────────────
  late AnimationController _pulseCtrl,
      _shimmerCtrl,
      _entryCtrl,
      _bgRotCtrl,
      _starCtrl,
      _floatCtrl;
  late Animation<double> _pulse, _shimmer, _bgRot, _starFade, _float;

  // ── State ─────────────────────────────────────────────────────
  String _userName = 'User';
  String _userEmail = '';
  int _dailyStreak = 0;
  String _city = 'Detecting...';
  double? _userLat, _userLon;
  String _temp = '--';
  String _weatherDesc = '';
  String _weatherIcon = '🌤';
  bool _locationLoading = true;

  String _englishDate = '';
  String _hijriDate = '';
  String _dayName = '';

  List<_PrayerTime> _prayers = [];
  _PrayerTime? _nextPrayer;
  Duration _timeToNext = Duration.zero;
  Timer? _countdownTimer;
  Timer? _statsTimer;
  bool _prayerLoading = true;

  // ── Progress — from tracker_data Hive box ─────────────────────
  int _prayersDone = 0;
  int _duasDone = 0;
  int _quranMin = 0;
  int _tasbeehTotal = 0;

  List<Tasbeeh> _tasbeehs = [];
  late Box<Tasbeeh> _tasbeehBox;

  int _reminderIndex = 0;

  final PrayerService _prayerService = PrayerService();

  // ─────────────────────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    _initAnims();
    try {
      _tasbeehBox = Hive.box<Tasbeeh>('tasbeehBox');
    } catch (_) {
      _tasbeehBox = Hive.box<Tasbeeh>('tasbeehBox');
    }
    _reminderIndex = DateTime.now().dayOfYear % _messages.length;
    _initAll();
    // Refresh progress every 30 sec for live updates
    _statsTimer =
        Timer.periodic(const Duration(seconds: 30), (_) => _loadProgress());
  }

  void _initAnims() {
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: .3, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _shimmerCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..repeat();
    _shimmer = Tween<double>(begin: -2.0, end: 2.0).animate(_shimmerCtrl);

    _entryCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))
      ..forward();

    _bgRotCtrl =
        AnimationController(vsync: this, duration: const Duration(seconds: 120))
          ..repeat();
    _bgRot = Tween<double>(begin: 0, end: 2 * math.pi).animate(_bgRotCtrl);

    _starCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 3000))
      ..repeat(reverse: true);
    _starFade = Tween<double>(begin: .3, end: .9)
        .animate(CurvedAnimation(parent: _starCtrl, curve: Curves.easeInOut));

    _floatCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 4000))
      ..repeat(reverse: true);
    _float = Tween<double>(begin: -6.0, end: 6.0)
        .animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _shimmerCtrl.dispose();
    _entryCtrl.dispose();
    _bgRotCtrl.dispose();
    _starCtrl.dispose();
    _floatCtrl.dispose();
    _countdownTimer?.cancel();
    _statsTimer?.cancel();
    super.dispose();
  }

  Future<void> _initAll() async {
    await Future.wait([
      _loadUser(),
      _loadDates(),
      _loadLocation(),
      _loadPrayers(),
    ]);
    _loadProgress();
    _loadTasbeehs();
  }

  // ── Load user ─────────────────────────────────────────────────
  Future<void> _loadUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final box = Hive.box('settings');
      if (mounted) {
        setState(() {
          _userName = user?.displayName?.split(' ').first ?? 'User';
          _userEmail = user?.email ?? '';
          _dailyStreak = box.get('dailyStreak', defaultValue: 0) as int;
        });
      }
    } catch (_) {}
  }

  // ── Load dates ────────────────────────────────────────────────
  Future<void> _loadDates() async {
    try {
      final now = DateTime.now();
      String hijri = '';
      try {
        hijri = await HijriDateService.getHijriDate();
      } catch (_) {}
      if (mounted) {
        setState(() {
          _englishDate = DateFormat('dd MMMM yyyy').format(now);
          _hijriDate = hijri;
          _dayName = DateFormat('EEEE').format(now);
        });
      }
    } catch (_) {}
  }

  // ── Load location ─────────────────────────────────────────────
  Future<void> _loadLocation() async {
    try {
      final pos = await LocationService.getCurrentLocation();
      if (pos != null) {
        _userLat = pos.latitude;
        _userLon = pos.longitude;
        final city = await LocationService.getCityName(pos);
        final wx = await WeatherService.getWeather(pos.latitude, pos.longitude);
        if (mounted) {
          setState(() {
            _city = city;
            _temp = wx['temperature'] ?? '--';
            _weatherDesc = wx['condition'] ?? '';
            _weatherIcon = wx['icon'] ?? '🌤';
            _locationLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _city = 'Lahore, PK';
            _locationLoading = false;
          });
        }
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _city = 'Lahore, PK';
          _locationLoading = false;
        });
      }
    }
  }

  // ── Load prayers (with Tahajjud) ──────────────────────────────
  Future<void> _loadPrayers() async {
    try {
      final data = await _prayerService.getPrayerMap();
      if (data != null && mounted) {
        final now = DateTime.now();
        // Get Fajr & Isha to compute Tahajjud
        final fajrStr = data['fajr'] ?? '5:15 AM';
        final ishaStr = data['isha'] ?? '7:30 PM';
        final tahajjudStr = _calcTahajjud(ishaStr, fajrStr, now);

        final prayers = <_PrayerTime>[
          _PrayerTime('Tahajjud', tahajjudStr, _C.tahajjud, '🌌'),
          _PrayerTime('Fajr', fajrStr, _C.fajr, '🌙'),
          _PrayerTime('Sunrise', data['sunrise'] ?? '6:30 AM', _C.dhuhr, '🌅'),
          _PrayerTime('Dhuhr', data['dhuhr'] ?? '12:30 PM', _C.dhuhr, '☀️'),
          _PrayerTime('Asr', data['asr'] ?? '3:45 PM', _C.asr, '🌤'),
          _PrayerTime(
              'Maghrib', data['maghrib'] ?? '6:10 PM', _C.maghrib, '🌇'),
          _PrayerTime('Isha', ishaStr, _C.isha, '🌃'),
        ];
        _assignNextPrayer(prayers, now);
      } else {
        _loadStaticPrayers();
      }
    } catch (_) {
      _loadStaticPrayers();
    }
  }

  /// Calculate Tahajjud as last 1/3 of night (between Isha and Fajr)
  String _calcTahajjud(String ishaStr, String fajrStr, DateTime base) {
    try {
      final isha = _parseTime(ishaStr, base)!;
      var fajr = _parseTime(fajrStr, base)!;
      // Fajr is next morning
      if (fajr.isBefore(isha)) fajr = fajr.add(const Duration(days: 1));
      final nightDur = fajr.difference(isha);
      final tahajjud =
          isha.add(Duration(seconds: (nightDur.inSeconds * 2 / 3).round()));
      return DateFormat('h:mm a').format(tahajjud);
    } catch (_) {
      return '2:00 AM';
    }
  }

  void _loadStaticPrayers() {
    final now = DateTime.now();
    final prayers = <_PrayerTime>[
      _PrayerTime('Tahajjud', '2:00 AM', _C.tahajjud, '🌌'),
      _PrayerTime('Fajr', '5:15 AM', _C.fajr, '🌙'),
      _PrayerTime('Sunrise', '6:30 AM', _C.dhuhr, '🌅'),
      _PrayerTime('Dhuhr', '12:30 PM', _C.dhuhr, '☀️'),
      _PrayerTime('Asr', '3:45 PM', _C.asr, '🌤'),
      _PrayerTime('Maghrib', '6:10 PM', _C.maghrib, '🌇'),
      _PrayerTime('Isha', '7:30 PM', _C.isha, '🌃'),
    ];
    _assignNextPrayer(prayers, now);
  }

  void _assignNextPrayer(List<_PrayerTime> prayers, DateTime now) {
    for (final p in prayers) {
      p.parsedTime = _parseTime(p.timeStr, now);
      if (p.parsedTime != null && p.parsedTime!.isBefore(now)) {
        p.isPassed = true;
      }
    }
    _PrayerTime? next;
    for (final p in prayers) {
      if (p.parsedTime != null && p.parsedTime!.isAfter(now)) {
        next ??= p;
        p.isNext = (p == next);
        break;
      }
    }
    if (mounted) {
      setState(() {
        _prayers = prayers;
        _nextPrayer = next;
        _prayerLoading = false;
        if (next?.parsedTime != null) {
          _timeToNext = next!.parsedTime!.difference(now);
        }
      });
    }
    _startCountdown();
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_nextPrayer?.parsedTime != null) {
        final rem = _nextPrayer!.parsedTime!.difference(DateTime.now());
        if (rem.isNegative) {
          _loadPrayers();
        } else {
          setState(() => _timeToNext = rem);
        }
      }
    });
  }

  DateTime? _parseTime(String t, DateTime base) {
    try {
      final p = DateFormat('h:mm a').parse(t.trim().toUpperCase());
      return DateTime(base.year, base.month, base.day, p.hour, p.minute);
    } catch (_) {
      return null;
    }
  }

  // ── Load progress from tracker_data Hive box (live) ──────────
  Future<void> _loadProgress() async {
    try {
      final box = await Hive.openBox('tracker_data');
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final raw = box.get(today);
      if (raw != null) {
        final d = Map<String, dynamic>.from(raw as Map);
        final p = Map<String, dynamic>.from(d['prayers'] as Map? ?? {});
        final prays = p.values.where((v) => v == true).length;
        final duas = (d['duasCount'] as int?) ?? 0;
        final qmin = (d['quranMin'] as int?) ?? 0;
        final tasb = (d['tasbeehCount'] as int?) ?? 0;
        // Also sum tasbeeh from tasbeeh box
        int tasbeehSum = tasb;
        try {
          tasbeehSum +=
              _tasbeehBox.values.fold<int>(0, (s, t) => s + t.currentCount);
        } catch (_) {}

        if (mounted) {
          setState(() {
            _prayersDone = prays;
            _duasDone = duas;
            _quranMin = qmin;
            _tasbeehTotal = tasbeehSum;
          });
        }
      } else {
        // Fallback to UserStatsService
        final stats = await UserStatsService.getTodaysStats();
        if (mounted) {
          setState(() {
            _prayersDone = (stats['prayersCompleted'] as int?) ?? 0;
            _duasDone = (stats['duasCompleted'] as int?) ?? 0;
            _quranMin = (stats['quranTime'] as int?) ?? 0;
            _tasbeehTotal =
                _tasbeehBox.values.fold(0, (s, t) => s + t.currentCount);
          });
        }
      }
    } catch (_) {}
  }

  void _loadTasbeehs() {
    try {
      final list = _tasbeehBox.values.toList();
      if (mounted) {
        setState(() {
          _tasbeehs = list;
          _tasbeehTotal += list.fold<int>(0, (s, t) => s + t.currentCount);
        });
      }
    } catch (_) {}
  }

  String _formatCountdown(Duration d) {
    if (d.isNegative) return '00:00';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  void _go(Widget screen) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  // ── City picker sheet ─────────────────────────────────────────
  void _showCityPicker() {
    String query = '';
    String? selectedCountry;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => DraggableScrollableSheet(
          initialChildSize: .88,
          maxChildSize: .96,
          minChildSize: .5,
          builder: (_, scrollCtrl) => Container(
            decoration: const BoxDecoration(
                color: Color(0xFF111111),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
            child: Column(children: [
              // Handle
              Container(
                  margin: const EdgeInsets.only(top: 10),
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: const Color(0xFF3A3A3A))),
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(children: [
                  const Text('🌍', style: TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text('City Chunein',
                          style: TextStyles.bodyMediumDark
                              .copyWith(fontWeight: FontWeight.w800))),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: const Color(0xFF222222),
                            border: Border.all(color: const Color(0xFF333333))),
                        child: const Icon(Icons.close_rounded,
                            color: Color(0xFF888888), size: 16)),
                  ),
                ]),
              ),
              // Search
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF2A2A2A))),
                  child: Row(children: [
                    const SizedBox(width: 14),
                    const Icon(Icons.search_rounded,
                        size: 18, color: Color(0xFF5A5A5A)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: TextField(
                      onChanged: (v) => setS(() => query = v.toLowerCase()),
                      style: TextStyles.bodySmallDark,
                      cursorColor: _C.gold,
                      decoration: InputDecoration(
                        hintText: 'City ya country dhundho...',
                        hintStyle: TextStyles.label
                            .copyWith(color: const Color(0xFF4A4A4A)),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    )),
                  ]),
                ),
              ),
              const SizedBox(height: 8),
              // GPS option
              GestureDetector(
                onTap: () async {
                  Navigator.pop(ctx);
                  setState(() {
                    _city = 'Detecting...';
                    _locationLoading = true;
                  });
                  await _loadLocation();
                  await _loadPrayers();
                },
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        gradient: LinearGradient(colors: [
                          _C.gold.withOpacity(.15),
                          _C.gold.withOpacity(.05)
                        ]),
                        border: Border.all(color: _C.gold.withOpacity(.4))),
                    child: Row(children: [
                      const Text('📍', style: TextStyle(fontSize: 18)),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text('GPS se current location use karo',
                              style: TextStyles.bodySmallDark.copyWith(
                                  color: _C.gold,
                                  fontWeight: FontWeight.w700))),
                      Icon(Icons.arrow_forward_ios_rounded,
                          size: 12, color: _C.gold.withOpacity(.6)),
                    ]),
                  ),
                ),
              ),
              // City list
              Expanded(
                  child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
                children: _worldCities.entries.expand((entry) {
                  final countryMatches =
                      entry.key.toLowerCase().contains(query);
                  final cities = entry.value
                      .where((c) =>
                          query.isEmpty ||
                          c.toLowerCase().contains(query) ||
                          countryMatches)
                      .toList();
                  if (cities.isEmpty) return <Widget>[];

                  return [
                    // Country header
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 12, 0, 6),
                      child: Text(entry.key,
                          style: TextStyles.label.copyWith(
                              color: _C.gold,
                              fontWeight: FontWeight.w800,
                              fontSize: 11)),
                    ),
                    // Cities wrap
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: cities
                          .map((city) => GestureDetector(
                                onTap: () {
                                  Navigator.pop(ctx);
                                  setState(() => _city = city);
                                  // Reload prayers with new city if possible
                                  _loadPrayers();
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: _city == city
                                          ? _C.gold.withOpacity(.2)
                                          : const Color(0xFF1A1A1A),
                                      border: Border.all(
                                          color: _city == city
                                              ? _C.gold.withOpacity(.5)
                                              : const Color(0xFF282828))),
                                  child: Text(city,
                                      style: TextStyles.label.copyWith(
                                          color: _city == city
                                              ? _C.gold
                                              : const Color(0xFFAAAAAA),
                                          fontWeight: _city == city
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                          fontSize: 11)),
                                ),
                              ))
                          .toList(),
                    ),
                  ];
                }).toList(),
              )),
            ]),
          ),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _C.bg,
      body: RefreshIndicator(
        color: _C.gold,
        backgroundColor: _C.bgCard,
        onRefresh: _initAll,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverHeader(),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                  16, 0, 16, MediaQuery.of(context).padding.bottom + 90),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildNextPrayerCard(),
                  const SizedBox(height: 14),
                  _buildPrayerTimesRow(),
                  const SizedBox(height: 18),
                  _buildSectionHeader('Quick Access', null),
                  const SizedBox(height: 12),
                  _buildQuickGrid(),
                  const SizedBox(height: 18),
                  _buildReminderCard(),
                  const SizedBox(height: 18),
                  _buildTasbeehCard(),
                  const SizedBox(height: 18),
                  _buildProgressCard(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // HEADER
  // ══════════════════════════════════════════════════════════════
  Widget _buildSliverHeader() => SliverAppBar(
        expandedHeight: 285,
        pinned: true,
        floating: false,
        backgroundColor: _C.bg,
        automaticallyImplyLeading: false,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarIconBrightness: Brightness.light),
        title: _buildCollapsedBar(),
        actions: const [SizedBox.shrink()],
        flexibleSpace: FlexibleSpaceBar(
          collapseMode: CollapseMode.parallax,
          background: _buildHeaderBg(),
        ),
      );

  // ── Collapsed bar (pinned) ────────────────────────────────────
  Widget _buildCollapsedBar() => AnimatedBuilder(
        animation: _entryCtrl,
        builder: (_, __) => Row(children: [
          // ── Splash logo ──────────────────────────────────────────
          GestureDetector(
            onTap: () {
              // Open side drawer via HomeScreen's scaffold key
              // This is called from HomeDashboard inside HomeScreen
              final state = context.findAncestorStateOfType<_HomeScreenState>();
              state?._scaffoldKey.currentState?.openDrawer();
            },
            child: AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) => Stack(alignment: Alignment.center, children: [
                // Outer glow ring
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        _C.gold.withOpacity(.25 * _pulse.value),
                        Colors.transparent,
                      ])),
                ),
                // Gold border circle
                Container(
                  width: 34, height: 34,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                          begin: Alignment(-.7, -.8),
                          end: Alignment(.7, .8),
                          colors: [Color(0xFF2A1E00), Color(0xFF0F0C06)]),
                      border: Border.all(
                          color: _C.gold.withOpacity(.7), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                            color: _C.gold.withOpacity(.3), blurRadius: 10),
                        const BoxShadow(color: Colors.black, blurRadius: 4),
                      ]),
                  // Splash-style logo: crescent + star
                  child: Stack(alignment: Alignment.center, children: [
                    const Text('☪',
                        style: TextStyle(fontSize: 17, color: _C.gold)),
                    Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: _C.goldLt.withOpacity(.8)))),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('DeenConnect',
                  style: TextStyles.bodyMediumDark.copyWith(
                      color: _C.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
              GestureDetector(
                onTap: _showCityPicker,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text(_locationLoading ? 'Detecting...' : _city,
                      style: TextStyles.label.copyWith(
                          color: _C.textMut, fontSize: 10, letterSpacing: .3)),
                  const SizedBox(width: 3),
                  Icon(Icons.keyboard_arrow_down_rounded,
                      size: 13, color: _C.textMut.withOpacity(.6)),
                ]),
              ),
            ],
          )),
          // ── 3D Notification icon ──────────────────────────────────
          GestureDetector(
            onTap: () => _go(const NotificationsScreen()),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                      begin: Alignment(-.5, -1),
                      end: Alignment(.5, 1),
                      colors: [Color(0xFFCC6040), Color(0xFF7A2A10)]),
                  border: Border.all(
                      color: const Color(0xFFCC6040).withOpacity(.5), width: 1),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFFCC6040).withOpacity(.35),
                        blurRadius: 12,
                        offset: const Offset(0, 3)),
                    const BoxShadow(
                        color: Colors.black,
                        blurRadius: 8,
                        offset: Offset(1, 2)),
                  ]),
              child: Stack(alignment: Alignment.center, children: [
                // Top highlight
                Positioned(
                    top: 5,
                    left: 7,
                    child: Container(
                        width: 18,
                        height: 5,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: LinearGradient(colors: [
                              Colors.white.withOpacity(.25),
                              Colors.transparent
                            ])))),
                const Icon(Icons.notifications_rounded,
                    color: Colors.white, size: 18),
                // Badge
                Positioned(
                    top: 5,
                    right: 5,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _C.goldLt,
                          border: Border.all(
                              color: const Color(0xFF7A2A10), width: 1.5),
                          boxShadow: [
                            BoxShadow(
                                color: _C.gold.withOpacity(.6), blurRadius: 4)
                          ]),
                    )),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          // ── 3D Settings icon ──────────────────────────────────────
          GestureDetector(
            onTap: () => _go(const SettingsScreen()),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                      begin: Alignment(-.5, -1),
                      end: Alignment(.5, 1),
                      colors: [Color(0xFF4A9070), Color(0xFF1E5038)]),
                  border: Border.all(
                      color: const Color(0xFF4A9070).withOpacity(.5), width: 1),
                  boxShadow: [
                    BoxShadow(
                        color: const Color(0xFF4A9070).withOpacity(.35),
                        blurRadius: 12,
                        offset: const Offset(0, 3)),
                    const BoxShadow(
                        color: Colors.black,
                        blurRadius: 8,
                        offset: Offset(1, 2)),
                  ]),
              child: Stack(alignment: Alignment.center, children: [
                Positioned(
                    top: 5,
                    left: 7,
                    child: Container(
                        width: 18,
                        height: 5,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: LinearGradient(colors: [
                              Colors.white.withOpacity(.25),
                              Colors.transparent
                            ])))),
                const Icon(Icons.settings_rounded,
                    color: Colors.white, size: 18),
              ]),
            ),
          ),
          const SizedBox(width: 4),
        ]),
      );

  // ── Header background (stars + mosque PNG + crescent) ─────────
  Widget _buildHeaderBg() => AnimatedBuilder(
        animation:
            Listenable.merge([_pulseCtrl, _starCtrl, _floatCtrl, _bgRotCtrl]),
        builder: (_, __) => Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF0A0804),
                  Color(0xFF0F0B06),
                  Color(0xFF080808)
                ]),
          ),
          child: Stack(children: [
            // Rotating geo bg
            Positioned.fill(
                child:
                    CustomPaint(painter: _HeaderGeoPainter(rot: _bgRot.value))),
            // Ambient glow
            Positioned(
                top: -40,
                left: 0,
                right: 0,
                child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                        gradient: RadialGradient(
                            center: const Alignment(0, .5),
                            radius: .9,
                            colors: [
                          _C.gold.withOpacity(.1 * _pulse.value),
                          Colors.transparent,
                        ])))),
            // Stars
            Positioned.fill(
                child: CustomPaint(
                    painter: _StarfieldPainter(opacity: _starFade.value))),

            // ── Mosque PNG ────────────────────────────────────────
            // User ne khud assets/images/mosque.png rakhna hai
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Transform.translate(
                offset: Offset(0, _float.value * 0.2),
                child: Image.asset(
                  'assets/images/mosque.png',
                  height: 350,
                  fit: BoxFit.fill,
                  alignment: Alignment.bottomCenter,
                  // Agar image na mile to placeholder
                  errorBuilder: (_, __, ___) => const SizedBox(height: 110),
                ),
              ),
            ),

            // Floating crescent
            Positioned(
                top: 70,
                right: 28,
                child: Transform.translate(
                  offset: Offset(0, _float.value),
                  child: Stack(alignment: Alignment.center, children: [
                    Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(colors: [
                              _C.gold.withOpacity(.35 * _pulse.value),
                              Colors.transparent
                            ]))),
                    CustomPaint(
                        painter: _CrescentPainter(), size: const Size(34, 34)),
                  ]),
                )),

            // Header content
            SafeArea(
                child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text('بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيْمِ',
                          style: TextStyles.arabicMicro.copyWith(
                              color: _C.gold.withOpacity(.55), fontSize: 12)),
                    ]),
                    const SizedBox(height: 18),
                    Text('Assalamu Alaikum,',
                        style: TextStyles.bodySmall.copyWith(
                            color: _C.textSec,
                            letterSpacing: 1.5,
                            fontSize: 11)),
                    const SizedBox(height: 3),
                    Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Expanded(
                          child: Text(_userName,
                              style: TextStyles.h1.copyWith(
                                  fontSize: 30,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -.5,
                                  height: 1.1))),
                      if (_dailyStreak > 0) _streakBadge(),
                    ]),
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      child: Row(children: [
                        // City chip — tappable
                        GestureDetector(
                          onTap: _showCityPicker,
                          child: _chip('📍', _locationLoading ? '...' : _city,
                              _C.gold, const Color(0xFF080808)),
                        ),
                        const SizedBox(width: 8),
                        if (_dayName.isNotEmpty) ...[
                          _chip('📅', _dayName, Colors.white.withOpacity(.1),
                              _C.textSec),
                          const SizedBox(width: 8),
                        ],
                        if (_hijriDate.isNotEmpty) ...[
                          _chip('☪️', _hijriDate, _C.bdrGold, _C.goldLt),
                          const SizedBox(width: 8),
                        ],
                      ]),
                    ),
                    const SizedBox(height: 10),
                    if (!_locationLoading)
                      Row(children: [
                        Text(_weatherIcon,
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Text('$_temp  ·  $_weatherDesc',
                            style: TextStyles.bodySmall
                                .copyWith(color: _C.textSec, fontSize: 12)),
                      ]),
                  ]),
            )),
          ]),
        ),
      );

  // ══════════════════════════════════════════════════════════════
  // NEXT PRAYER CARD
  // ══════════════════════════════════════════════════════════════
  Widget _buildNextPrayerCard() {
    if (_prayerLoading) return _shimBox(130, 20);
    final next = _nextPrayer;
    if (next == null) {
      return _darkCard(
          child: Center(
              child: Text('All prayers completed today! 🌙 Alhamdulillah',
                  style:
                      TextStyles.bodyMediumDark.copyWith(color: _C.textSec))));
    }

    return AnimatedBuilder(
      animation: Listenable.merge([_pulseCtrl, _shimmerCtrl]),
      builder: (_, __) => GestureDetector(
        onTap: () => _go(const PrayerTimesScreen()),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              gradient: LinearGradient(
                  begin: const Alignment(-.8, -.8),
                  end: const Alignment(.8, .8),
                  colors: [
                    next.color.withOpacity(.22),
                    _C.bgCard,
                    next.color.withOpacity(.08),
                  ]),
              borderRadius: BorderRadius.circular(24),
              border:
                  Border.all(color: next.color.withOpacity(.35), width: 1.5),
              boxShadow: [
                BoxShadow(
                    color: next.color.withOpacity(.25 * _pulse.value),
                    blurRadius: 40,
                    offset: const Offset(0, 8)),
                const BoxShadow(
                    color: Colors.black, blurRadius: 20, offset: Offset(0, 4)),
              ]),
          child: Row(children: [
            // 3D icon
            Stack(alignment: Alignment.center, children: [
              Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [
                        next.color.withOpacity(.3 * _pulse.value),
                        Colors.transparent
                      ]))),
              Transform.translate(
                  offset: const Offset(3, 5),
                  child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: next.color.withOpacity(.08)))),
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                        begin: const Alignment(-.7, -.9),
                        end: const Alignment(.7, .9),
                        colors: [next.color.withOpacity(.3), _C.bgCard]),
                    border: Border.all(
                        color: next.color.withOpacity(.5), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(.4), blurRadius: 12)
                    ]),
                child: Center(
                    child:
                        Text(next.emoji, style: const TextStyle(fontSize: 28))),
              ),
              Positioned(
                  top: 8,
                  left: 14,
                  child: Container(
                      width: 20,
                      height: 8,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          gradient: LinearGradient(colors: [
                            Colors.white.withOpacity(.2),
                            Colors.transparent
                          ])))),
            ]),
            const SizedBox(width: 16),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Text('NEXT PRAYER',
                        style: TextStyles.label.copyWith(
                            color: next.color.withOpacity(.8),
                            letterSpacing: 2,
                            fontSize: 9)),
                    const SizedBox(width: 8),
                    Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: next.color.withOpacity(.15),
                            borderRadius: BorderRadius.circular(4),
                            border:
                                Border.all(color: next.color.withOpacity(.3))),
                        child: Text('LIVE',
                            style: TextStyles.label.copyWith(
                                color: next.color,
                                fontSize: 7,
                                letterSpacing: 1.5))),
                  ]),
                  const SizedBox(height: 3),
                  Text(next.name,
                      style: TextStyles.h1.copyWith(
                          fontSize: 26,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.5)),
                  const SizedBox(height: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        color: next.color.withOpacity(.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: next.color.withOpacity(.25))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(Icons.timer_outlined,
                          size: 13, color: next.color.withOpacity(.8)),
                      const SizedBox(width: 5),
                      Text(_formatCountdown(_timeToNext),
                          style: TextStyles.bodyMediumDark.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              fontFeatures: [
                                const FontFeature.tabularFigures()
                              ])),
                      const SizedBox(width: 5),
                      Text('remaining',
                          style: TextStyles.bodySmall
                              .copyWith(color: _C.textSec, fontSize: 11)),
                    ]),
                  ),
                ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(next.timeStr,
                  style: TextStyles.h2.copyWith(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                      color: next.color.withOpacity(.15),
                      shape: BoxShape.circle,
                      border: Border.all(color: next.color.withOpacity(.3))),
                  child: Icon(Icons.arrow_forward_ios_rounded,
                      color: next.color, size: 12)),
            ]),
          ]),
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // PRAYER TIMES ROW (with Tahajjud)
  // ══════════════════════════════════════════════════════════════
  Widget _buildPrayerTimesRow() {
    if (_prayerLoading) return _shimBox(96, 16);
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _prayers.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final p = _prayers[i];
          return AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (_, __) => GestureDetector(
              onTap: () => _go(const PrayerTimesScreen()),
              child: Container(
                width: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                      begin: const Alignment(-.5, -1),
                      end: const Alignment(.5, 1),
                      colors: p.isNext
                          ? [p.color.withOpacity(.28), _C.bgCard]
                          : [_C.bgCard, _C.bgCard]),
                  border: Border.all(
                      color: p.isNext
                          ? p.color.withOpacity(.7)
                          : p.isPassed
                              ? _C.border.withOpacity(.4)
                              : _C.border,
                      width: p.isNext ? 1.5 : 1),
                  boxShadow: p.isNext
                      ? [
                          BoxShadow(
                              color: p.color.withOpacity(.25 * _pulse.value),
                              blurRadius: 20,
                              offset: const Offset(0, 4)),
                          const BoxShadow(color: Colors.black, blurRadius: 8),
                        ]
                      : [const BoxShadow(color: Colors.black, blurRadius: 6)],
                ),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(p.emoji, style: const TextStyle(fontSize: 22)),
                      const SizedBox(height: 5),
                      Text(p.name,
                          style: TextStyles.label.copyWith(
                              color: p.isNext
                                  ? Colors.white
                                  : p.isPassed
                                      ? _C.textMut.withOpacity(.5)
                                      : _C.textSec,
                              fontSize: 9,
                              letterSpacing: 1)),
                      const SizedBox(height: 3),
                      Text(p.timeStr,
                          style: TextStyles.bodySmall.copyWith(
                              color: p.isNext
                                  ? Colors.white
                                  : p.isPassed
                                      ? _C.textMut
                                      : _C.textPr,
                              fontWeight:
                                  p.isNext ? FontWeight.w700 : FontWeight.w500,
                              fontSize: 10)),
                      if (p.isNext)
                        Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 28,
                            height: 2,
                            decoration: BoxDecoration(
                                gradient: LinearGradient(colors: [
                                  Colors.transparent,
                                  p.color,
                                  Colors.transparent
                                ]),
                                borderRadius: BorderRadius.circular(2))),
                    ]),
              ),
            ),
          );
        },
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // QUICK ACCESS GRID — 3D Box style
  // ══════════════════════════════════════════════════════════════
  Widget _buildQuickGrid() {
    final items = [
      _QuickItem('Qibla', '🧭', _C.asr, const Color(0xFF1E5038),
          () => _go(const QiblaScreen())),
      _QuickItem('Tasbeeh', '📿', _C.gold, const Color(0xFF5A3800),
          () => _go(const TasbeehDashboard())),
      _QuickItem('Quran', '📖', _C.isha, const Color(0xFF2A1A58),
          () => _go(const QuranScreen())),
      _QuickItem('Duas', '🤲', _C.maghrib, const Color(0xFF5A2010),
          () => _go(const DuasScreen())),
      _QuickItem('Tracker', '📊', _C.asr, const Color(0xFF1E4030),
          () => _go(const TrackerScreen())),
      _QuickItem('Calendar', '📅', _C.fajr, const Color(0xFF1A2A48),
          () => _go(const CalendarScreen())),
      _QuickItem('Hadith', '💡', const Color(0xFF9A7020),
          const Color(0xFF3A2800), () => _go(const HadithCategoryScreen())),
      _QuickItem('99 Names', '✨', _C.dhuhr, const Color(0xFF4A3000),
          () => _go(const AllahNamesScreen())),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 10,
          mainAxisSpacing: 12,
          childAspectRatio: .78),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final item = items[i];
        return AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (_, __) => GestureDetector(
            onTap: item.onTap,
            child: Column(children: [
              // ── 3D Box ────────────────────────────────────────
              Stack(alignment: Alignment.center, children: [
                // Ambient glow
                Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: RadialGradient(colors: [
                          item.color.withOpacity(.2 * _pulse.value),
                          Colors.transparent
                        ]))),
                // Box shadow (3D depth offset)
                Transform.translate(
                    offset: const Offset(3, 5),
                    child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: item.color2.withOpacity(.6)))),
                // Main 3D box
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                          begin: const Alignment(-.6, -.8),
                          end: const Alignment(.6, .8),
                          colors: [
                            item.color.withOpacity(.28),
                            item.color2,
                            item.color.withOpacity(.08),
                          ]),
                      border: Border.all(
                          color: item.color.withOpacity(.45), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                            color: item.color.withOpacity(.25), blurRadius: 16),
                        const BoxShadow(
                            color: Colors.black,
                            blurRadius: 8,
                            offset: Offset(0, 3)),
                      ]),
                  child: Center(
                      child: Text(item.emoji,
                          style: const TextStyle(fontSize: 22))),
                ),
                // Top-left highlight (3D shine)
                Positioned(
                    top: 7,
                    left: 11,
                    child: Container(
                        width: 22,
                        height: 7,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            gradient: LinearGradient(colors: [
                              Colors.white.withOpacity(.2),
                              Colors.transparent
                            ])))),
                // Right edge (3D side)
                Positioned(
                    right: 4,
                    top: 12,
                    child: Container(
                        width: 3,
                        height: 28,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: item.color.withOpacity(.15)))),
                // Bottom edge
                Positioned(
                    bottom: 4,
                    left: 11,
                    child: Container(
                        height: 3,
                        width: 30,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: Colors.black.withOpacity(.4)))),
              ]),
              const SizedBox(height: 7),
              Text(item.label,
                  style: TextStyles.bodySmall.copyWith(
                      color: _C.textSec,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: .3),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ]),
          ),
        );
      },
    );
  }

  // ══════════════════════════════════════════════════════════════
  // DAILY MESSAGE CARD (36 messages, English + Urdu)
  // ══════════════════════════════════════════════════════════════
  Widget _buildReminderCard() {
    final msg = _messages[_reminderIndex];
    final isQ = msg.type == 'Quran';
    final typeColor = isQ
        ? _C.isha
        : msg.type == 'Hadith'
            ? _C.asr
            : _C.gold;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: const Alignment(-1, -1),
              end: const Alignment(1, 1),
              colors: [
                typeColor.withOpacity(.18),
                _C.bgCard,
                typeColor.withOpacity(.05),
              ]),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _C.gold.withOpacity(.22), width: 1),
          boxShadow: const [
            BoxShadow(color: Colors.black, blurRadius: 16, offset: Offset(0, 4))
          ]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: typeColor.withOpacity(.12),
                    border: Border.all(color: typeColor.withOpacity(.3))),
                child: Center(
                    child: Text(
                        isQ
                            ? '📖'
                            : msg.type == 'Quote'
                                ? '✍️'
                                : '💡',
                        style: const TextStyle(fontSize: 14)))),
            const SizedBox(width: 10),
            Text(msg.type == 'Quran' ? 'Quranic Verse' : 'Message of the Day',
                style: TextStyles.bodySmall.copyWith(
                    color: typeColor,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .5,
                    fontSize: 11)),
          ]),
          Row(children: [
            // Prev
            GestureDetector(
                onTap: () => setState(() => _reminderIndex =
                    (_reminderIndex - 1 + _messages.length) % _messages.length),
                child: _miniBtn(Icons.chevron_left_rounded)),
            const SizedBox(width: 6),
            // Next
            GestureDetector(
                onTap: () => setState(() =>
                    _reminderIndex = (_reminderIndex + 1) % _messages.length),
                child: _miniBtn(Icons.chevron_right_rounded)),
          ]),
        ]),
        const SizedBox(height: 14),
        AnimatedBuilder(
          animation: _shimmerCtrl,
          builder: (_, __) => Container(
              height: 1,
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment(_shimmer.value - 1.5, 0),
                      end: Alignment(_shimmer.value + 1.5, 0),
                      colors: [
                    Colors.transparent,
                    _C.gold.withOpacity(.5),
                    _C.goldLt,
                    _C.gold.withOpacity(.5),
                    Colors.transparent,
                  ]))),
        ),
        const SizedBox(height: 16),
        // English
        Text('"${msg.en}"',
            style: TextStyles.bodyMediumDark.copyWith(
                color: Colors.white,
                height: 1.8,
                fontStyle: FontStyle.italic,
                fontSize: 14),
            textAlign: TextAlign.center),
        const SizedBox(height: 12),
        // Urdu
        // Urdu
// Urdu
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: typeColor.withOpacity(.06),
            border: Border.all(color: typeColor.withOpacity(.15)),
          ),
          child: Text(
            msg.ur,
            style: const TextStyle(
              fontFamily: 'Nastaliq',
              fontSize: 13,
              color: _C.textSec,
              height: 1.8,
            ),
            textAlign: TextAlign.right,
          ),
        ),

        const SizedBox(height: 14),
        Container(
            height: 1,
            decoration: BoxDecoration(
                gradient: LinearGradient(colors: [
              Colors.transparent,
              _C.gold.withOpacity(.3),
              Colors.transparent,
            ]))),
        const SizedBox(height: 12),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Row(children: [
            Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: typeColor.withOpacity(.1),
                    border: Border.all(color: typeColor.withOpacity(.3))),
                child: Text(msg.type,
                    style: TextStyles.label.copyWith(
                        color: typeColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 8))),
            const SizedBox(width: 8),
            Text('— ${msg.ref}',
                style: TextStyles.bodySmall.copyWith(
                    color: _C.goldLt,
                    fontWeight: FontWeight.w600,
                    fontSize: 11)),
          ]),
          Row(children: [
            _miniBtn(Icons.share_outlined),
            const SizedBox(width: 6),
            _miniBtn(Icons.bookmark_border_rounded),
          ]),
        ]),
        const SizedBox(height: 8),
        // Message counter
        Center(
            child: Text('${_reminderIndex + 1} / ${_messages.length}',
                style:
                    TextStyles.label.copyWith(color: _C.textMut, fontSize: 9))),
      ]),
    );
  }

  // ══════════════════════════════════════════════════════════════
  // TASBEEH CARD
  // ══════════════════════════════════════════════════════════════
  Widget _buildTasbeehCard() => _darkCard(
        title: 'Tasbeeh',
        titleAction: GestureDetector(
            onTap: () => _go(const TasbeehDashboard()),
            child: Text('See all',
                style: TextStyles.bodySmall
                    .copyWith(color: _C.gold, fontWeight: FontWeight.w600))),
        child: Column(children: [
          if (_tasbeehs.isEmpty)
            GestureDetector(
              onTap: () => _go(const AddTasbeehScreen()),
              child: Container(
                height: 72,
                decoration: BoxDecoration(
                    color: _C.gold.withOpacity(.06),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _C.gold.withOpacity(.2))),
                child: const Center(
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add_circle_outline, color: _C.gold, size: 20),
                  SizedBox(width: 8),
                  Text('Add your first Tasbeeh',
                      style: TextStyle(
                          color: _C.gold, fontWeight: FontWeight.w600)),
                ])),
              ),
            )
          else
            ...(_tasbeehs.take(3).map((t) {
              final prog = t.targetCount > 0
                  ? (t.currentCount / t.targetCount).clamp(0.0, 1.0)
                  : 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => _go(TasbeehScreen(tasbeeh: t)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                        color: _C.bgCardUp,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: _C.border)),
                    child: Row(children: [
                      SizedBox(
                          width: 42,
                          height: 42,
                          child: Stack(alignment: Alignment.center, children: [
                            CircularProgressIndicator(
                                value: prog,
                                strokeWidth: 3,
                                backgroundColor: _C.border,
                                valueColor:
                                    const AlwaysStoppedAnimation(_C.gold)),
                            Text('${(prog * 100).toInt()}%',
                                style: TextStyles.bodySmall.copyWith(
                                    color: _C.gold,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w700)),
                          ])),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(t.arabicText,
                                style: TextStyles.arabic.copyWith(
                                    fontSize: 18,
                                    color: _C.textPr,
                                    height: 1.4)),
                            Text(t.name,
                                style: TextStyles.bodySmall
                                    .copyWith(color: _C.textMut, fontSize: 11)),
                          ])),
                      Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${t.currentCount}',
                                style: TextStyles.h2.copyWith(
                                    fontSize: 20,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800)),
                            Text('/ ${t.targetCount}',
                                style: TextStyles.bodySmall
                                    .copyWith(color: _C.textMut, fontSize: 10)),
                          ]),
                      const SizedBox(width: 8),
                      Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _C.gold.withOpacity(.12),
                              border:
                                  Border.all(color: _C.gold.withOpacity(.3))),
                          child: const Icon(Icons.play_arrow_rounded,
                              color: _C.gold, size: 16)),
                    ]),
                  ),
                ),
              );
            })),
          const SizedBox(height: 4),
          GestureDetector(
            onTap: () => _go(const AddTasbeehScreen()),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                  color: _C.gold.withOpacity(.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _C.gold.withOpacity(.22))),
              child: const Center(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.add_rounded, color: _C.gold, size: 18),
                SizedBox(width: 6),
                Text('New Tasbeeh',
                    style: TextStyle(
                        color: _C.gold,
                        fontWeight: FontWeight.w600,
                        fontSize: 13)),
              ])),
            ),
          ),
        ]),
      );

  // ══════════════════════════════════════════════════════════════
  // PROGRESS CARD — live from tracker_data Hive
  // ══════════════════════════════════════════════════════════════
  Widget _buildProgressCard() {
    final total = ((_prayersDone / 5) * .4 +
        (_duasDone / 10).clamp(.0, 1.0) * .25 +
        (_quranMin / 20).clamp(.0, 1.0) * .2 +
        (_tasbeehTotal / 99).clamp(.0, 1.0) * .15);

    final stats = [
      ('🕌', 'Prayers', '$_prayersDone / 5', _C.fajr, _prayersDone / 5),
      (
        '🤲',
        'Duas',
        '$_duasDone / 10',
        _C.maghrib,
        (_duasDone / 10).clamp(.0, 1.0)
      ),
      (
        '📖',
        'Quran',
        '${_quranMin}min',
        _C.isha,
        (_quranMin / 20).clamp(.0, 1.0)
      ),
      (
        '📿',
        'Tasbeeh',
        '$_tasbeehTotal / 99',
        _C.gold,
        (_tasbeehTotal / 99).clamp(.0, 1.0)
      ),
    ];

    return _darkCard(
      title: "Today's Progress",
      titleAction: Row(children: [
        // Live indicator
        Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: total > .0 ? _C.asr : _C.textMut)),
        const SizedBox(width: 5),
        Text('Live',
            style: TextStyles.label.copyWith(
                color: total > .0 ? _C.asr : _C.textMut,
                fontSize: 9,
                fontWeight: FontWeight.w700)),
        const SizedBox(width: 10),
        GestureDetector(
            onTap: () => _go(const TrackerScreen()),
            child: Text('Details',
                style: TextStyles.bodySmall
                    .copyWith(color: _C.gold, fontWeight: FontWeight.w600))),
      ]),
      child: Column(children: [
        // Arc progress
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: SizedBox(
            height: 110,
            child: Stack(alignment: Alignment.center, children: [
              AnimatedBuilder(
                  animation: _pulseCtrl,
                  builder: (_, __) => CustomPaint(
                      painter: _ArcPainter(value: total, pulse: _pulse.value),
                      size: const Size(110, 110))),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Text('${(total * 100).toInt()}%',
                    style: TextStyles.h1.copyWith(
                        fontSize: 26,
                        color: Colors.white,
                        fontWeight: FontWeight.w800)),
                Text('Overall',
                    style: TextStyles.bodySmall.copyWith(
                        color: _C.textMut, fontSize: 10, letterSpacing: 1)),
              ]),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        // Stat bars
        ...stats.map((s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(children: [
                Text(s.$1, style: const TextStyle(fontSize: 16)),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(s.$2,
                                style: TextStyles.bodySmall.copyWith(
                                    color: _C.textSec,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600)),
                            Text(s.$3,
                                style: TextStyles.bodySmall.copyWith(
                                    color: s.$4,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700)),
                          ]),
                      const SizedBox(height: 5),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Stack(children: [
                          Container(height: 6, color: _C.border),
                          AnimatedContainer(
                              duration: const Duration(milliseconds: 800),
                              curve: Curves.easeOutCubic,
                              height: 6,
                              width: (MediaQuery.of(context).size.width - 100) *
                                  s.$5,
                              decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                      colors: [s.$4.withOpacity(.7), s.$4]),
                                  borderRadius: BorderRadius.circular(4),
                                  boxShadow: [
                                    BoxShadow(
                                        color: s.$4.withOpacity(.4),
                                        blurRadius: 6)
                                  ])),
                        ]),
                      ),
                    ])),
              ]),
            )),
        // Tap to open tracker
        GestureDetector(
          onTap: () => _go(const TrackerScreen()),
          child: Container(
            height: 40,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(colors: [
                  _C.gold.withOpacity(.12),
                  _C.gold.withOpacity(.05)
                ]),
                border: Border.all(color: _C.gold.withOpacity(.2))),
            child: Center(
                child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.open_in_new_rounded, size: 14, color: _C.gold),
              const SizedBox(width: 6),
              Text('Full Tracker kholein',
                  style: TextStyles.label.copyWith(
                      color: _C.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 11)),
            ])),
          ),
        ),
      ]),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────
  Widget _buildSectionHeader(String title, Widget? action) =>
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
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
          Text(title,
              style: TextStyles.h3.copyWith(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
        ]),
        if (action != null) action,
      ]);

  Widget _darkCard(
          {required Widget child, String? title, Widget? titleAction}) =>
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            color: _C.bgCard,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _C.border),
            boxShadow: const [
              BoxShadow(
                  color: Colors.black, blurRadius: 12, offset: Offset(0, 4))
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (title != null) ...[
            _buildSectionHeader(title, titleAction),
            const SizedBox(height: 16)
          ],
          child,
        ]),
      );

  Widget _shimBox(double h, double r) => Container(
        height: h,
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
            color: _C.bgCard,
            borderRadius: BorderRadius.circular(r),
            border: Border.all(color: _C.border)),
        child: AnimatedBuilder(
          animation: _shimmerCtrl,
          builder: (_, __) => ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(_shimmer.value - 1, 0),
              end: Alignment(_shimmer.value + 1, 0),
              colors: [
                Colors.transparent,
                _C.bgCardUp.withOpacity(.8),
                Colors.transparent
              ],
            ).createShader(bounds),
            child: Container(
                decoration: BoxDecoration(
                    color: _C.bgCardUp,
                    borderRadius: BorderRadius.circular(r))),
          ),
        ),
      );

  Widget _chip(String icon, String text, Color bg, Color textColor) =>
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(.08))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(icon, style: const TextStyle(fontSize: 11)),
          const SizedBox(width: 5),
          Text(text,
              style: TextStyle(
                  color: textColor, fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      );

  Widget _streakBadge() => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
            gradient: LinearGradient(colors: [
              const Color(0xFFFF6B35).withOpacity(.2),
              const Color(0xFFFFAA6B).withOpacity(.1)
            ]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFFF6B35).withOpacity(.4))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('🔥', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 4),
          Text('$_dailyStreak day streak',
              style: const TextStyle(
                  color: Color(0xFFFFAA6B),
                  fontSize: 11,
                  fontWeight: FontWeight.w700)),
        ]),
      );

  Widget _miniBtn(IconData icon) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(.05),
            border: Border.all(color: _C.border)),
        child: Icon(icon, color: _C.textMut, size: 13),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
// PAINTERS
// ─────────────────────────────────────────────────────────────────────────────
class _HeaderGeoPainter extends CustomPainter {
  final double rot;
  const _HeaderGeoPainter({required this.rot});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final paint = Paint()
      ..color = const Color(0xFFD4A843).withOpacity(.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .6;

    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(rot);
    for (int i = 0; i < 5; i++) {
      canvas.drawCircle(Offset.zero, 60.0 + i * 40, paint);
    }
    for (int i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawLine(Offset(math.cos(a) * 30, math.sin(a) * 30),
          Offset(math.cos(a) * 220, math.sin(a) * 220), paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_HeaderGeoPainter old) => old.rot != rot;
}

class _StarfieldPainter extends CustomPainter {
  final double opacity;
  const _StarfieldPainter({required this.opacity});

  static final _rng = math.Random(42);
  static final _stars = List.generate(
      24, (_) => Offset(_rng.nextDouble() * 400, _rng.nextDouble() * 300));

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(opacity * .7);
    for (int i = 0; i < _stars.length; i++) {
      final r = (i % 3 == 0) ? 1.5 : 1.0;
      canvas.drawCircle(
          Offset(_stars[i].dx * size.width / 400,
              _stars[i].dy * size.height / 300),
          r,
          paint);
    }
  }

  @override
  bool shouldRepaint(_StarfieldPainter old) => old.opacity != opacity;
}

class _CrescentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4A843)
      ..style = PaintingStyle.fill;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final path = Path()
      ..addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
    final cutPath = Path()
      ..addOval(Rect.fromCircle(
          center: Offset(cx + r * .4, cy - r * .1), radius: r * .82));
    canvas.drawPath(
        Path.combine(PathOperation.difference, path, cutPath), paint);
    canvas.drawCircle(Offset(cx + r * .55, cy - r * .55), r * .18, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _ArcPainter extends CustomPainter {
  final double value, pulse;
  const _ArcPainter({required this.value, required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2 - 8;

    final bg = Paint()
      ..color = const Color(0xFF242424)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final fg = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 2 * math.pi - math.pi / 2,
        colors: [Color(0xFFA07C28), Color(0xFFD4A843), Color(0xFFECC96A)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    final glow = Paint()
      ..color = const Color(0xFFD4A843).withOpacity(.2 * pulse)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    const start = -math.pi / 2;
    canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), start,
        2 * math.pi, false, bg);
    if (value > 0) {
      canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), start,
          2 * math.pi * value, false, glow);
      canvas.drawArc(Rect.fromCircle(center: Offset(cx, cy), radius: r), start,
          2 * math.pi * value, false, fg);
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.value != value || old.pulse != pulse;
}

// ── Date extension ────────────────────────────────────────────
extension on DateTime {
  int get dayOfYear => difference(DateTime(year, 1, 1)).inDays;
}
