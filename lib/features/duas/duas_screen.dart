import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';

// ═══════════════════════════════════════════════════════════════════
// PUBSPEC — already in project:
//   hive_flutter: ^1.1.0
//
// OPTIONAL (for real share):
//   share_plus: ^7.0.0
//   → then replace _shareText() body with:
//      Share.share(text);
// ═══════════════════════════════════════════════════════════════════

// ── Data Models ───────────────────────────────────────────────────
class DuaCategory {
  final String id;
  final String title;
  final String arabicTitle;
  final String emoji;
  final Color color;

  const DuaCategory({
    required this.id,
    required this.title,
    required this.arabicTitle,
    required this.emoji,
    required this.color,
  });
}

class Dua {
  final String id;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String urduTranslation;
  final String reference;
  final String category;
  final int times; // kitni baar parhni chahiye

  const Dua({
    required this.id,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.urduTranslation,
    required this.reference,
    required this.category,
    this.times = 1,
  });
}

// ── Hive Keys ─────────────────────────────────────────────────────
const _kBox = 'duas_prefs';
const _kFavs = 'favorites'; // List<String> of Dua ids
const _kReadToday = 'read_today'; // List<String> of Dua ids
const _kLastDate = 'last_read_date'; // String 'yyyy-MM-dd'

// ═══════════════════════════════════════════════════════════════════
// DUAS SCREEN
// ═══════════════════════════════════════════════════════════════════
class DuasScreen extends StatefulWidget {
  const DuasScreen({super.key});
  @override
  State<DuasScreen> createState() => _DuasScreenState();
}

class _DuasScreenState extends State<DuasScreen> with TickerProviderStateMixin {
  // ── Hive ──────────────────────────────────────────────────────
  late Box _box;
  Set<String> _favorites = {};
  Set<String> _readToday = {};
  bool _hiveReady = false;

  // ── UI state ──────────────────────────────────────────────────
  int _selectedCat = 0;
  bool _favsOnly = false;
  final _searchCtrl = TextEditingController();

  // ── Animations ────────────────────────────────────────────────
  late final AnimationController _glowCtrl;
  late final Animation<double> _glow;

  // ══════════════════════════════════════════════════════════════
  // DATA — Categories
  // ══════════════════════════════════════════════════════════════
  static const List<DuaCategory> _cats = [
    DuaCategory(
        id: 'all',
        title: 'All Duas',
        arabicTitle: 'كل الأدعية',
        emoji: '🤲',
        color: AppColors.gold),
    DuaCategory(
        id: 'morning',
        title: 'Morning',
        arabicTitle: 'أذكار الصباح',
        emoji: '🌅',
        color: AppColors.fajr),
    DuaCategory(
        id: 'evening',
        title: 'Evening',
        arabicTitle: 'أذكار المساء',
        emoji: '🌙',
        color: AppColors.isha),
    DuaCategory(
        id: 'sleep',
        title: 'Sleep',
        arabicTitle: 'أذكار النوم',
        emoji: '😴',
        color: Color(0xFF8060C0)),
    DuaCategory(
        id: 'prayer',
        title: 'Prayer',
        arabicTitle: 'أدعية الصلاة',
        emoji: '🕌',
        color: AppColors.asr),
    DuaCategory(
        id: 'food',
        title: 'Food',
        arabicTitle: 'أدعية الطعام',
        emoji: '🍽️',
        color: AppColors.maghrib),
    DuaCategory(
        id: 'travel',
        title: 'Travel',
        arabicTitle: 'أدعية السفر',
        emoji: '✈️',
        color: AppColors.fajr),
    DuaCategory(
        id: 'quranic',
        title: 'Quranic',
        arabicTitle: 'أدعية قرآنية',
        emoji: '📖',
        color: AppColors.asr),
    DuaCategory(
        id: 'wudu',
        title: 'Wudu',
        arabicTitle: 'أدعية الوضوء',
        emoji: '💧',
        color: AppColors.fajr),
    DuaCategory(
        id: 'anxiety',
        title: 'Anxiety',
        arabicTitle: 'دعاء الهم',
        emoji: '🫀',
        color: AppColors.maghrib),
    DuaCategory(
        id: 'rain',
        title: 'Rain',
        arabicTitle: 'دعاء المطر',
        emoji: '🌧️',
        color: AppColors.fajr),
    DuaCategory(
        id: 'parents',
        title: 'Parents',
        arabicTitle: 'دعاء الوالدين',
        emoji: '❤️',
        color: Color(0xFFCC5080)),
  ];

  // ══════════════════════════════════════════════════════════════
  // DATA — All Duas
  // ══════════════════════════════════════════════════════════════
  static const List<Dua> _allDuas = [
    // ── MORNING (12) ──────────────────────────────────────────
    Dua(
        id: 'm1',
        category: 'morning',
        times: 1,
        title: 'Morning Kingdom',
        arabic:
            'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ',
        transliteration:
            'Asbahna wa asbahal-mulku lillah walhamdulillah la ilaha illallah wahdahu la sharika lah',
        translation:
            'We have reached the morning and at this very time all sovereignty belongs to Allah, and all praise is for Allah.',
        urduTranslation:
            'ہم صبح کو پہنچ گئے اور اس وقت تمام بادشاہی اللہ کی ہے، تمام تعریف اللہ کے لیے ہے۔ اللہ کے سوا کوئی معبود نہیں۔',
        reference: 'Muslim 2723'),

    Dua(
        id: 'm2',
        category: 'morning',
        times: 3,
        title: 'Protection from Evil Creation',
        arabic:
            'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
        transliteration:
            'A\'udhu bi kalimatillahit-tammati min sharri ma khalaq',
        translation:
            'I seek refuge in the perfect words of Allah from the evil of what He has created.',
        urduTranslation:
            'میں اللہ کے کامل کلمات کی پناہ لیتا ہوں اس کی مخلوقات کے شر سے۔',
        reference: 'Tirmidhi 3604'),

    Dua(
        id: 'm3',
        category: 'morning',
        times: 1,
        title: 'Morning Prayer',
        arabic:
            'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ النُّشُورُ',
        transliteration:
            'Allahumma bika asbahna wa bika amsayna wa bika nahya wa bika namutu wa ilaykan-nushur',
        translation:
            'O Allah, by Your will we reached the morning. By Your will we live, die, and unto You is the resurrection.',
        urduTranslation:
            'اے اللہ! تیری ہی مدد سے ہم صبح کو پہنچے، تیری ہی مرضی سے زندہ رہتے اور مرتے ہیں اور تیری ہی طرف لوٹنا ہے۔',
        reference: 'Tirmidhi 3391'),

    Dua(
        id: 'm4',
        category: 'morning',
        times: 100,
        title: 'Morning Tasbih',
        arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
        transliteration: 'Subhanallahi wa bihamdihi',
        translation: 'How perfect Allah is and I praise Him.',
        urduTranslation: 'اللہ پاک ہے اور میں اس کی حمد کرتا ہوں۔',
        reference: 'Muslim 2692'),

    Dua(
        id: 'm5',
        category: 'morning',
        times: 1,
        title: 'Knowledge, Rizq & Deeds',
        arabic:
            'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْماً نَافِعاً وَرِزْقاً طَيِّباً وَعَمَلاً مُتَقَبَّلاً',
        transliteration:
            'Allahumma inni as\'aluka \'ilman nafi\'an wa rizqan tayyiban wa \'amalan mutaqabbalan',
        translation:
            'O Allah, I ask You for beneficial knowledge, goodly provision, and accepted deeds.',
        urduTranslation:
            'اے اللہ! میں تجھ سے نفع بخش علم، پاکیزہ رزق اور قبولیت والے عمل کی دعا کرتا ہوں۔',
        reference: 'Ibn Majah 925'),

    Dua(
        id: 'm6',
        category: 'morning',
        times: 3,
        title: 'Protection by Allah\'s Name',
        arabic:
            'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
        transliteration:
            'Bismillahil-ladhi la yadurru ma\'asmihi shai\'un fil-ardi wa la fis-sama\'i wa huwassami\'ul-\'alim',
        translation:
            'In the name of Allah, with Whose name nothing can cause harm on earth or in the heavens.',
        urduTranslation:
            'اس اللہ کے نام سے جس کے نام کے ساتھ زمین و آسمان کی کوئی چیز نقصان نہیں پہنچا سکتی۔',
        reference: 'Abu Dawud 5088'),

    Dua(
        id: 'm7',
        category: 'morning',
        times: 3,
        title: 'Morning Health',
        arabic:
            'اللَّهُمَّ عَافِنِي فِي بَدَنِي اللَّهُمَّ عَافِنِي فِي سَمْعِي اللَّهُمَّ عَافِنِي فِي بَصَرِي',
        transliteration:
            'Allahumma \'afini fi badani, Allahumma \'afini fi sam\'i, Allahumma \'afini fi basari',
        translation:
            'O Allah, grant me health in my body, in my hearing, and in my sight.',
        urduTranslation:
            'اے اللہ! مجھے میرے جسم، سماعت اور بصارت میں عافیت دے۔',
        reference: 'Tirmidhi 3491'),

    Dua(
        id: 'm8',
        category: 'morning',
        times: 7,
        title: 'Paradise & Protection',
        arabic:
            'اللَّهُمَّ إِنِّي أَسْأَلُكَ الْجَنَّةَ وَأَعُوذُ بِكَ مِنَ النَّارِ',
        transliteration:
            'Allahumma inni as\'alukal-jannata wa a\'udhu bika minan-nar',
        translation:
            'O Allah, I ask You for Paradise and seek refuge from Hellfire.',
        urduTranslation:
            'اے اللہ! میں تجھ سے جنت مانگتا ہوں اور جہنم سے تیری پناہ چاہتا ہوں۔',
        reference: 'Abu Dawud 792'),

    Dua(
        id: 'm9',
        category: 'morning',
        times: 100,
        title: 'Forgiveness (Sayyid al-Istighfar)',
        arabic:
            'أَسْتَغْفِرُ اللَّهَ الْعَظِيمَ الَّذِي لاَ إِلَهَ إِلاَّ هُوَ الْحَيُّ الْقَيُّومُ وَأَتُوبُ إِلَيْهِ',
        transliteration:
            'Astaghfirullahal-\'Adheem alladhi la ilaha illa huwal-hayyul-qayyum wa atubu ilaih',
        translation:
            'I seek the forgiveness of Allah the Mighty, Whom there is none worthy of worship except Him, and I repent to Him.',
        urduTranslation:
            'میں عظیم اللہ سے بخشش مانگتا ہوں جس کے سوا کوئی معبود نہیں اور میں اسی کی طرف رجوع کرتا ہوں۔',
        reference: 'Tirmidhi 3577'),

    Dua(
        id: 'm10',
        category: 'morning',
        times: 10,
        title: 'Morning Dhikr',
        arabic:
            'سُبْحَانَ اللَّهِ وَالْحَمْدُ لِلَّهِ وَلاَ إِلَهَ إِلاَّ اللَّهُ وَاللَّهُ أَكْبَرُ',
        transliteration:
            'Subhanallah, walhamdulillah, wa la ilaha illallah, wallahu akbar',
        translation:
            'How perfect Allah is, all praise is for Allah, none has the right to be worshipped except Allah, and Allah is the Greatest.',
        urduTranslation:
            'اللہ پاک ہے، تمام تعریف اللہ کے لیے ہے، اللہ کے سوا کوئی معبود برحق نہیں، اور اللہ سب سے بڑا ہے۔',
        reference: 'Muslim 2691'),

    Dua(
        id: 'm11',
        category: 'morning',
        times: 1,
        title: 'Protection from Kufr & Poverty',
        arabic: 'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْكُفْرِ وَالْفَقْرِ',
        transliteration: 'Allahumma inni a\'udhu bika minal-kufri wal-faqri',
        translation:
            'O Allah, I seek refuge with You from disbelief and poverty.',
        urduTranslation: 'اے اللہ! میں کفر اور فقیری سے تیری پناہ مانگتا ہوں۔',
        reference: 'Abu Dawud 5090'),

    Dua(
        id: 'm12',
        category: 'morning',
        times: 1,
        title: 'Guidance for the Day',
        arabic:
            'اللَّهُمَّ اهْدِنِي فِيمَنْ هَدَيْتَ وَعَافِنِي فِيمَنْ عَافَيْتَ وَتَوَلَّنِي فِيمَنْ تَوَلَّيْتَ',
        transliteration:
            'Allahumma ihdini fi man hadayta wa \'afini fi man \'afayta wa tawallani fi man tawallayta',
        translation:
            'O Allah, guide me among those You have guided and grant me well-being among those You have granted well-being.',
        urduTranslation:
            'اے اللہ! مجھے ان لوگوں میں رہنمائی دے جنہیں تو نے رہنمائی دی اور ان میں عافیت دے جنہیں تو نے عافیت دی۔',
        reference: 'Abu Dawud 1425'),

    // ── EVENING (8) ───────────────────────────────────────────
    Dua(
        id: 'e1',
        category: 'evening',
        times: 1,
        title: 'Evening Kingdom',
        arabic:
            'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ',
        transliteration:
            'Amsayna wa amsal-mulku lillah walhamdulillah la ilaha illallah wahdahu la sharika lah',
        translation:
            'We have reached the evening and all sovereignty belongs to Allah, all praise is for Allah.',
        urduTranslation:
            'ہم شام کو پہنچ گئے اور اس وقت تمام بادشاہی اللہ کی ہے، تمام تعریف اللہ کے لیے ہے۔',
        reference: 'Muslim 2723'),

    Dua(
        id: 'e2',
        category: 'evening',
        times: 1,
        title: 'Evening Prayer',
        arabic:
            'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا وَبِكَ نَحْيَا وَبِكَ نَمُوتُ وَإِلَيْكَ الْمَصِيرُ',
        transliteration:
            'Allahumma bika amsayna wa bika asbahna wa bika nahya wa bika namutu wa ilaykal-masir',
        translation:
            'O Allah, by Your will we reached the evening and the morning. By Your will we live and die.',
        urduTranslation:
            'اے اللہ! تیری ہی مدد سے ہم شام کو پہنچے اور صبح کو، تیری ہی مرضی سے زندہ رہتے اور مرتے ہیں۔',
        reference: 'Tirmidhi 3391'),

    Dua(
        id: 'e3',
        category: 'evening',
        times: 1,
        title: 'Protection this Night',
        arabic:
            'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذِهِ اللَّيْلَةِ وَأَعُوذُ بِكَ مِنْ شَرِّ هَذِهِ اللَّيْلَةِ',
        transliteration:
            'Allahumma inni as\'aluka khaira hazihil-lailati wa a\'udhu bika min sharri hazihil-lailati',
        translation:
            'O Allah, I ask You for the good of this night and I seek refuge from its evil.',
        urduTranslation:
            'اے اللہ! میں تجھ سے اس رات کی بھلائی مانگتا ہوں اور اس کے شر سے پناہ چاہتا ہوں۔',
        reference: 'Abu Dawud 5066'),

    Dua(
        id: 'e4',
        category: 'evening',
        times: 3,
        title: 'Evening Tasbih',
        arabic:
            'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ عَدَدَ خَلْقِهِ وَرِضَا نَفْسِهِ وَزِنَةَ عَرْشِهِ وَمِدَادَ كَلِمَاتِهِ',
        transliteration:
            'Subhanallahi wa bihamdihi \'adada khalqihi wa rida nafsihi wa zinata \'arshihi wa midada kalimatihi',
        translation:
            'How perfect Allah is and I praise Him by the number of His creation, His pleasure, and the weight of His Throne.',
        urduTranslation:
            'اللہ پاک ہے اور میں اس کی حمد کرتا ہوں — اس کی مخلوقات کی تعداد، اس کی رضا اور عرش کے وزن کے برابر۔',
        reference: 'Muslim 2726'),

    Dua(
        id: 'e5',
        category: 'evening',
        times: 3,
        title: 'Ayatul Kursi',
        arabic:
            'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ',
        transliteration:
            'Allahu la ilaha illa huwal-hayyul-qayyum, la ta\'khudhuhu sinatun wa la nawm',
        translation:
            'Allah — there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep.',
        urduTranslation:
            'اللہ — اس کے سوا کوئی معبود نہیں، وہ ہمیشہ زندہ ہے، سب کا قیام اسی سے ہے۔ اسے نہ اونگھ آتی ہے نہ نیند۔',
        reference: 'Quran 2:255'),

    Dua(
        id: 'e6',
        category: 'evening',
        times: 1,
        title: 'Evening Sins Forgiveness',
        arabic:
            'اللَّهُمَّ اغْفِرْ لِي وَلِوَالِدَيَّ وَلِلْمُؤْمِنِينَ وَالْمُؤْمِنَاتِ',
        transliteration:
            'Allahummaghfir li wa li-walidayya wa lil-mu\'minina wal-mu\'minat',
        translation:
            'O Allah, forgive me, my parents, and all believing men and women.',
        urduTranslation:
            'اے اللہ! مجھے، میرے والدین کو اور تمام مومن مردوں اور عورتوں کو بخش دے۔',
        reference: 'Ibn Majah 887'),

    Dua(
        id: 'e7',
        category: 'evening',
        times: 1,
        title: 'Seeking Refuge at Dusk',
        arabic:
            'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
        transliteration:
            'A\'udhu bi kalimatillahit-tammati min sharri ma khalaq',
        translation:
            'I seek refuge in the perfect words of Allah from the evil of what He has created.',
        urduTranslation:
            'میں اللہ کے کامل کلمات کی پناہ لیتا ہوں اس کی مخلوقات کے شر سے۔',
        reference: 'Muslim 2709'),

    Dua(
        id: 'e8',
        category: 'evening',
        times: 1,
        title: 'Gratitude at Evening',
        arabic:
            'اللَّهُمَّ مَا أَمْسَى بِي مِنْ نِعْمَةٍ أَوْ بِأَحَدٍ مِنْ خَلْقِكَ فَمِنْكَ وَحْدَكَ لاَ شَرِيكَ لَكَ',
        transliteration:
            'Allahumma ma amsa bi min ni\'matin aw bi-ahadin min khalqika faminka wahdaka la sharika lak',
        translation:
            'O Allah, whatever blessing I or any of Your creation have received this evening is from You alone; You have no partner.',
        urduTranslation:
            'اے اللہ! جو بھی نعمت مجھے یا تیری مخلوق میں سے کسی کو اس شام ملی ہے وہ صرف تیری طرف سے ہے، تیرا کوئی شریک نہیں۔',
        reference: 'Abu Dawud 5073'),

    // ── SLEEP (6) ─────────────────────────────────────────────
    Dua(
        id: 's1',
        category: 'sleep',
        times: 1,
        title: 'Before Sleeping',
        arabic: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
        transliteration: 'Bismika Allahumma amutu wa ahya',
        translation: 'In Your name, O Allah, I die and I live.',
        urduTranslation:
            'تیرے نام کے ساتھ، اے اللہ! میں مرتا ہوں اور جیتا ہوں۔',
        reference: 'Bukhari 6324'),

    Dua(
        id: 's2',
        category: 'sleep',
        times: 1,
        title: 'Surrendering to Allah',
        arabic:
            'اللَّهُمَّ أَسْلَمْتُ نَفْسِي إِلَيْكَ وَوَجَّهْتُ وَجْهِي إِلَيْكَ وَفَوَّضْتُ أَمْرِي إِلَيْكَ',
        transliteration:
            'Allahumma aslamtu nafsi ilaika wa wajjahtu wajhi ilaika wa fawwadtu amri ilaika',
        translation:
            'O Allah, I submit myself to You, turn my face to You, and entrust my affairs to You.',
        urduTranslation:
            'اے اللہ! میں نے اپنے آپ کو تیرے حوالے کر دیا، اپنا رخ تیری طرف کر لیا اور معاملات تیرے سپرد کر دیے۔',
        reference: 'Bukhari 6312'),

    Dua(
        id: 's3',
        category: 'sleep',
        times: 1,
        title: 'Protection from Punishment',
        arabic: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
        transliteration: 'Allahumma qini \'adhabaka yawma tab\'athu \'ibadak',
        translation:
            'O Allah, protect me from Your punishment on the Day You resurrect Your servants.',
        urduTranslation:
            'اے اللہ! مجھے اپنے عذاب سے بچانا جس دن تو اپنے بندوں کو زندہ کرے گا۔',
        reference: 'Tirmidhi 3398'),

    Dua(
        id: 's4',
        category: 'sleep',
        times: 1,
        title: 'Gratitude Before Sleep',
        arabic:
            'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَكَفَانَا وَآوَانَا',
        transliteration:
            'Alhamdulillahil-ladhi at\'amana wa saqana wa kafana wa awana',
        translation:
            'All praise is for Allah, Who fed us and gave us drink, sufficed us and gave us shelter.',
        urduTranslation:
            'تمام تعریف اس اللہ کے لیے ہے جس نے ہمیں کھلایا، پلایا، کافی کیا اور پناہ دی۔',
        reference: 'Muslim 2715'),

    Dua(
        id: 's5',
        category: 'sleep',
        times: 3,
        title: 'Surah Al-Ikhlas (before sleep)',
        arabic:
            'قُلْ هُوَ اللَّهُ أَحَدٌ ۞ اللَّهُ الصَّمَدُ ۞ لَمْ يَلِدْ وَلَمْ يُولَدْ ۞ وَلَمْ يَكُنْ لَهُ كُفُوًا أَحَدٌ',
        transliteration:
            'Qul huwal-lahu ahad, Allahus-samad, lam yalid wa lam yulad, wa lam yakun lahu kufuwan ahad',
        translation:
            'Say: He is Allah, the One. Allah, the Eternal Refuge. He neither begets nor is born. Nor is there to Him any equivalent.',
        urduTranslation:
            'کہو: وہ اللہ ایک ہے۔ اللہ بے نیاز ہے۔ نہ اس سے کوئی پیدا ہوا اور نہ وہ کسی سے پیدا ہوا۔ اور نہ کوئی اس کا ہمسر ہے۔',
        reference: 'Quran 112'),

    Dua(
        id: 's6',
        category: 'sleep',
        times: 1,
        title: 'Tasbih before Sleep',
        arabic:
            'سُبْحَانَ اللَّهِ ثَلاَثاً وَثَلاَثِينَ وَالْحَمْدُ لِلَّهِ ثَلاَثاً وَثَلاَثِينَ وَاللَّهُ أَكْبَرُ أَرْبَعاً وَثَلاَثِينَ',
        transliteration:
            'Subhanallah (33x), Alhamdulillah (33x), Allahu Akbar (34x)',
        translation:
            'Say SubhanAllah 33 times, Alhamdulillah 33 times, and Allahu Akbar 34 times before sleeping.',
        urduTranslation:
            'سونے سے پہلے 33 بار سبحان اللہ، 33 بار الحمد للہ اور 34 بار اللہ اکبر کہو۔',
        reference: 'Bukhari 3113'),

    // ── PRAYER (6) ────────────────────────────────────────────
    Dua(
        id: 'p1',
        category: 'prayer',
        times: 1,
        title: 'Opening (Thana)',
        arabic:
            'سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ وَلاَ إِلَهَ غَيْرُكَ',
        transliteration:
            'Subhanaka Allahumma wa bihamdika wa tabarakas-muka wa ta\'ala jadduka wa la ilaha ghairuk',
        translation:
            'How perfect You are O Allah, and I praise You. Blessed be Your name. None worthy of worship besides You.',
        urduTranslation:
            'اے اللہ! تو پاک ہے اور میں تیری حمد کرتا ہوں۔ تیرا نام بابرکت ہے، تیری شان بلند ہے۔',
        reference: 'Abu Dawud 775'),

    Dua(
        id: 'p2',
        category: 'prayer',
        times: 3,
        title: 'Ruku Tasbih',
        arabic: 'سُبْحَانَ رَبِّيَ الْعَظِيمِ',
        transliteration: 'Subhana Rabbiyal-\'Adheem',
        translation: 'How perfect my Lord is, The Supreme.',
        urduTranslation: 'میرا عظیم رب پاک ہے۔',
        reference: 'Muslim 772'),

    Dua(
        id: 'p3',
        category: 'prayer',
        times: 3,
        title: 'Sujood Tasbih',
        arabic: 'سُبْحَانَ رَبِّيَ الأَعْلَى',
        transliteration: 'Subhana Rabbiyal-A\'la',
        translation: 'How perfect my Lord is, The Highest.',
        urduTranslation: 'میرا بلند رب پاک ہے۔',
        reference: 'Muslim 772'),

    Dua(
        id: 'p4',
        category: 'prayer',
        times: 1,
        title: 'Between Prostrations',
        arabic: 'رَبِّ اغْفِرْ لِي رَبِّ اغْفِرْ لِي',
        transliteration: 'Rabbigh-fir li, Rabbigh-fir li',
        translation: 'My Lord, forgive me. My Lord, forgive me.',
        urduTranslation: 'اے میرے رب! مجھے بخش دے، اے میرے رب! مجھے بخش دے۔',
        reference: 'Ibn Majah 897'),

    Dua(
        id: 'p5',
        category: 'prayer',
        times: 1,
        title: 'Tashahhud',
        arabic:
            'التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ السَّلاَمُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
        transliteration:
            'Attahiyyatu lillahi was-salawatu wat-tayyibat, assalamu \'alaika ayyuhan-nabiyyu wa rahmatullahi wa barakatuh',
        translation:
            'All compliments, prayers and pure words are due to Allah. Peace be upon you, O Prophet, and the mercy of Allah and His blessings.',
        urduTranslation:
            'تمام تعریفیں، نمازیں اور پاکیزہ کلمات اللہ کے لیے ہیں۔ اے نبی! آپ پر سلام ہو اور اللہ کی رحمت و برکتیں ہوں۔',
        reference: 'Bukhari 835'),

    Dua(
        id: 'p6',
        category: 'prayer',
        times: 1,
        title: 'After Salah',
        arabic:
            'اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ تَبَارَكْتَ ذَا الْجَلاَلِ وَالإِكْرَامِ',
        transliteration:
            'Allahumma antas-salam wa minkas-salam tabarakta dhaljilali wal-ikram',
        translation:
            'O Allah, You are Peace and from You is peace. Blessed are You, O Possessor of majesty and honor.',
        urduTranslation:
            'اے اللہ! تو سلامتی ہے اور تجھ سے سلامتی ہے۔ تو بابرکت ہے اے بزرگی اور کرم والے۔',
        reference: 'Muslim 591'),

    // ── FOOD (5) ──────────────────────────────────────────────
    Dua(
        id: 'f1',
        category: 'food',
        times: 1,
        title: 'Before Eating',
        arabic: 'بِسْمِ اللَّهِ',
        transliteration: 'Bismillah',
        translation: 'In the name of Allah.',
        urduTranslation: 'اللہ کے نام سے۔',
        reference: 'Bukhari 5376'),

    Dua(
        id: 'f2',
        category: 'food',
        times: 1,
        title: 'If Forgot Bismillah',
        arabic: 'بِسْمِ اللَّهِ أَوَّلَهُ وَآخِرَهُ',
        transliteration: 'Bismillahi awwalahu wa akhirahu',
        translation: 'In the name of Allah at its beginning and at its end.',
        urduTranslation: 'اللہ کے نام سے، شروع میں بھی اور آخر میں بھی۔',
        reference: 'Abu Dawud 3767'),

    Dua(
        id: 'f3',
        category: 'food',
        times: 1,
        title: 'After Eating',
        arabic:
            'الْحَمْدُ لِلَّهِ الَّذِي أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِينَ',
        transliteration:
            'Alhamdulillahil-ladhi at\'amana wa saqana wa ja\'alana muslimin',
        translation:
            'All praise is due to Allah who fed us, gave us drink and made us Muslims.',
        urduTranslation:
            'تمام تعریف اس اللہ کے لیے ہے جس نے ہمیں کھلایا، پلایا اور مسلمان بنایا۔',
        reference: 'Tirmidhi 3457'),

    Dua(
        id: 'f4',
        category: 'food',
        times: 1,
        title: 'Dua for Host',
        arabic: 'اللَّهُمَّ أَطْعِمْ مَنْ أَطْعَمَنِي وَاسْقِ مَنْ سَقَانِي',
        transliteration: 'Allahumma at\'im man at\'amani wasqi man saqani',
        translation:
            'O Allah, feed the one who has fed me and give drink to the one who has given me drink.',
        urduTranslation:
            'اے اللہ! اسے کھانا کھلا جس نے مجھے کھلایا اور اسے پلا جس نے مجھے پلایا۔',
        reference: 'Muslim 2055'),

    Dua(
        id: 'f5',
        category: 'food',
        times: 1,
        title: 'After Full Meal',
        arabic: 'الْحَمْدُ لِلَّهِ حَمْداً كَثِيراً طَيِّباً مُبَارَكاً فِيهِ',
        transliteration:
            'Alhamdulillahi hamdan kathiran tayyiban mubarakan fihi',
        translation:
            'All praise is due to Allah, abundant, pure, and blessed praise.',
        urduTranslation:
            'تمام تعریف اس اللہ کے لیے ہے، بہت زیادہ، پاکیزہ اور بابرکت حمد۔',
        reference: 'Bukhari 5459'),

    // ── TRAVEL (4) ────────────────────────────────────────────
    Dua(
        id: 't1',
        category: 'travel',
        times: 1,
        title: 'Starting Journey',
        arabic:
            'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا وَمَا كُنَّا لَهُ مُقْرِنِينَ وَإِنَّا إِلَى رَبِّنَا لَمُنْقَلِبُونَ',
        transliteration:
            'Subhanal-ladhi sakhkhara lana hadha wa ma kunna lahu muqrinin wa inna ila rabbina lamunqalibun',
        translation:
            'How perfect He is, the One Who has placed this at our service, and we could not have done so by ourselves, and to our Lord we will return.',
        urduTranslation:
            'وہ پاک ہے جس نے ہمارے لیے اسے مسخر کر دیا اور ہم اس پر قادر نہ تھے۔ اور بے شک ہمیں اپنے رب کی طرف لوٹنا ہے۔',
        reference: 'Quran 43:13-14'),

    Dua(
        id: 't2',
        category: 'travel',
        times: 3,
        title: 'Traveler\'s Prayer',
        arabic:
            'اللَّهُمَّ إِنَّا نَسْأَلُكَ فِي سَفَرِنَا هَذَا الْبِرَّ وَالتَّقْوَى وَمِنَ الْعَمَلِ مَا تَرْضَى',
        transliteration:
            'Allahumma inna nas\'aluka fi safarina hadhal-birra wat-taqwa wa minal-\'amali ma tarda',
        translation:
            'O Allah, we ask You on this journey for goodness, piety, and deeds that are pleasing to You.',
        urduTranslation:
            'اے اللہ! ہم اس سفر میں تجھ سے نیکی، تقوٰی اور ایسے عمل مانگتے ہیں جن سے تو راضی ہو۔',
        reference: 'Muslim 1342'),

    Dua(
        id: 't3',
        category: 'travel',
        times: 1,
        title: 'Returning from Journey',
        arabic: 'آيِبُونَ تَائِبُونَ عَابِدُونَ لِرَبِّنَا حَامِدُونَ',
        transliteration: 'A\'ibuna ta\'ibuna \'abiduna li-rabbina hamidun',
        translation: 'We return repentant, worshipping, and praising our Lord.',
        urduTranslation:
            'ہم توبہ کرتے، عبادت کرتے اور اپنے رب کی حمد کرتے ہوئے لوٹتے ہیں۔',
        reference: 'Bukhari 3084'),

    Dua(
        id: 't4',
        category: 'travel',
        times: 1,
        title: 'Entering New City',
        arabic: 'اللَّهُمَّ بَارِكْ لَنَا فِيهَا',
        transliteration: 'Allahumma barik lana fiha',
        translation: 'O Allah, bless us in it.',
        urduTranslation: 'اے اللہ! ہمارے لیے اس میں برکت عطا فرما۔',
        reference: 'Muslim 1374'),

    // ── QURANIC (8) ───────────────────────────────────────────
    Dua(
        id: 'q1',
        category: 'quranic',
        times: 1,
        title: 'Dua for Parents',
        arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيراً',
        transliteration: 'Rabbir-hamhuma kama rabbayani saghira',
        translation:
            'My Lord, have mercy upon them as they brought me up when I was small.',
        urduTranslation:
            'اے میرے رب! ان پر رحم کر جیسا کہ انہوں نے مجھے چھوٹا پالا۔',
        reference: 'Quran 17:24'),

    Dua(
        id: 'q2',
        category: 'quranic',
        times: 1,
        title: 'Increase in Knowledge',
        arabic: 'رَّبِّ زِدْنِي عِلْمًا',
        transliteration: 'Rabbi zidni \'ilma',
        translation: 'My Lord, increase me in knowledge.',
        urduTranslation: 'اے میرے رب! میرے علم میں اضافہ فرما۔',
        reference: 'Quran 20:114'),

    Dua(
        id: 'q3',
        category: 'quranic',
        times: 1,
        title: 'Good in Both Worlds',
        arabic:
            'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الآخِرَةِ حَسَنَةً وَقِنَا عَذَابَ النَّارِ',
        transliteration:
            'Rabbana atina fid-dunya hasanatan wa fil-akhirati hasanatan wa qina \'adhaban-nar',
        translation:
            'Our Lord, give us good in this world and good in the Hereafter, and protect us from the punishment of the Fire.',
        urduTranslation:
            'اے ہمارے رب! ہمیں دنیا میں بھلائی دے اور آخرت میں بھلائی دے اور ہمیں آگ کے عذاب سے بچا۔',
        reference: 'Quran 2:201'),

    Dua(
        id: 'q4',
        category: 'quranic',
        times: 1,
        title: 'Forgiveness & Mercy',
        arabic:
            'رَبَّنَا ظَلَمْنَا أَنفُسَنَا وَإِن لَّمْ تَغْفِرْ لَنَا وَتَرْحَمْنَا لَنَكُونَنَّ مِنَ الْخَاسِرِينَ',
        transliteration:
            'Rabbana thalamna anfusana wa illam taghfir lana wa tarhamna lanakunanna minal-khasirin',
        translation:
            'Our Lord, we have wronged ourselves. If You do not forgive us and have mercy, we will be among the losers.',
        urduTranslation:
            'اے ہمارے رب! ہم نے اپنے آپ پر ظلم کیا، اگر تو ہمیں نہ بخشے اور رحم نہ کرے تو ہم نقصان اٹھانے والوں میں سے ہوں گے۔',
        reference: 'Quran 7:23'),

    Dua(
        id: 'q5',
        category: 'quranic',
        times: 1,
        title: 'Relief from Distress (Yunus)',
        arabic:
            'لاَ إِلَهَ إِلاَّ أَنْتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ',
        transliteration:
            'La ilaha illa anta subhanaka inni kuntu minaz-zalimin',
        translation:
            'There is no deity except You; exalted are You. Indeed, I have been of the wrongdoers.',
        urduTranslation:
            'تیرے سوا کوئی معبود نہیں، تو پاک ہے، میں ظالموں میں سے ہوں۔',
        reference: 'Quran 21:87'),

    Dua(
        id: 'q6',
        category: 'quranic',
        times: 1,
        title: 'Dua for Spouse & Children',
        arabic:
            'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ وَاجْعَلْنَا لِلْمُتَّقِينَ إِمَامًا',
        transliteration:
            'Rabbana hab lana min azwajina wa dhurriyatina qurrata a\'yunin waj\'alna lil-muttaqina imama',
        translation:
            'Our Lord, grant us from among our wives and offspring comfort to our eyes and make us an example for the righteous.',
        urduTranslation:
            'اے ہمارے رب! ہمیں اپنی بیویوں اور اولاد میں سے آنکھوں کی ٹھنڈک دے اور ہمیں پرہیزگاروں کا امام بنا۔',
        reference: 'Quran 25:74'),

    Dua(
        id: 'q7',
        category: 'quranic',
        times: 3,
        title: 'Sufficient is Allah',
        arabic: 'حَسْبُنَا اللَّهُ وَنِعْمَ الْوَكِيلُ',
        transliteration: 'Hasbunallahu wa ni\'mal-wakil',
        translation:
            'Sufficient for us is Allah, and He is the best Disposer of affairs.',
        urduTranslation: 'ہمارے لیے اللہ کافی ہے اور وہ بہترین کارساز ہے۔',
        reference: 'Quran 3:173'),

    Dua(
        id: 'q8',
        category: 'quranic',
        times: 1,
        title: 'Steadfast Heart',
        arabic:
            'رَبَّنَا لاَ تُزِغْ قُلُوبَنَا بَعْدَ إِذْ هَدَيْتَنَا وَهَبْ لَنَا مِن لَّدُنكَ رَحْمَةً',
        transliteration:
            'Rabbana la tuzigh qulubana ba\'da idh hadaytana wa hab lana min ladunka rahmatan',
        translation:
            'Our Lord, do not let our hearts deviate after You have guided us and grant us mercy from Yourself.',
        urduTranslation:
            'اے ہمارے رب! ہمارے دلوں کو ٹیڑھا نہ کر اس کے بعد کہ تو نے ہمیں ہدایت دی اور ہمیں اپنی طرف سے رحمت عطا کر۔',
        reference: 'Quran 3:8'),

    // ── WUDU (4) ──────────────────────────────────────────────
    Dua(
        id: 'w1',
        category: 'wudu',
        times: 1,
        title: 'Before Wudu',
        arabic: 'بِسْمِ اللَّهِ',
        transliteration: 'Bismillah',
        translation: 'In the name of Allah.',
        urduTranslation: 'اللہ کے نام سے۔',
        reference: 'Abu Dawud 101'),

    Dua(
        id: 'w2',
        category: 'wudu',
        times: 1,
        title: 'After Wudu',
        arabic:
            'أَشْهَدُ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ وَأَشْهَدُ أَنَّ مُحَمَّداً عَبْدُهُ وَرَسُولُهُ',
        transliteration:
            'Ashhadu al-la ilaha illallahu wahdahu la sharika lahu wa ashhadu anna Muhammadan \'abduhu wa rasuluh',
        translation:
            'I bear witness that none has the right to be worshipped except Allah, alone, and I bear witness that Muhammad is His slave and His Messenger.',
        urduTranslation:
            'میں گواہی دیتا ہوں کہ اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے اور میں گواہی دیتا ہوں کہ محمد ﷺ اس کے بندے اور رسول ہیں۔',
        reference: 'Muslim 234'),

    Dua(
        id: 'w3',
        category: 'wudu',
        times: 1,
        title: 'During Wudu - Face',
        arabic:
            'اللَّهُمَّ بَيِّضْ وَجْهِي يَوْمَ تَبْيَضُّ وُجُوهٌ وَتَسْوَدُّ وُجُوهٌ',
        transliteration:
            'Allahumma bayyid wajhi yawma tabyaddu wujuhun wa taswaddu wujuh',
        translation:
            'O Allah, brighten my face on the Day when faces will be bright and faces will be darkened.',
        urduTranslation:
            'اے اللہ! اس دن میرا چہرہ روشن کر جب کچھ چہرے روشن ہوں گے اور کچھ سیاہ۔',
        reference: 'Ibn Majah 462'),

    Dua(
        id: 'w4',
        category: 'wudu',
        times: 1,
        title: 'Entering Mosque after Wudu',
        arabic: 'اللَّهُمَّ افْتَحْ لِي أَبْوَابَ رَحْمَتِكَ',
        transliteration: 'Allahummaftah li abwaba rahmatik',
        translation: 'O Allah, open for me the doors of Your mercy.',
        urduTranslation: 'اے اللہ! میرے لیے اپنی رحمت کے دروازے کھول دے۔',
        reference: 'Muslim 713'),

    // ── ANXIETY (5) ───────────────────────────────────────────
    Dua(
        id: 'a1',
        category: 'anxiety',
        times: 1,
        title: 'Dua for Anxiety & Sorrow',
        arabic:
            'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحَزَنِ وَالْعَجْزِ وَالْكَسَلِ وَالْجُبْنِ وَالْبُخْلِ',
        transliteration:
            'Allahumma inni a\'udhu bika minal-hammi wal-hazani wal-\'ajzi wal-kasali wal-jubni wal-bukhli',
        translation:
            'O Allah, I seek refuge in You from anxiety, sorrow, incapacity, laziness, cowardice and miserliness.',
        urduTranslation:
            'اے اللہ! میں تجھ سے فکر، غم، بے بسی، سستی، بزدلی اور بخل سے پناہ مانگتا ہوں۔',
        reference: 'Bukhari 6369'),

    Dua(
        id: 'a2',
        category: 'anxiety',
        times: 1,
        title: 'Dua of Yunus (Distress)',
        arabic:
            'لاَ إِلَهَ إِلاَّ أَنتَ سُبْحَانَكَ إِنِّي كُنتُ مِنَ الظَّالِمِينَ',
        transliteration:
            'La ilaha illa anta subhanaka inni kuntu minaz-zalimin',
        translation:
            'None has the right to be worshipped except You. How perfect You are. Indeed, I have been among the wrongdoers.',
        urduTranslation:
            'تیرے سوا کوئی معبود نہیں، تو پاک ہے، بے شک میں ظالموں میں سے ہوں۔',
        reference: 'Quran 21:87'),

    Dua(
        id: 'a3',
        category: 'anxiety',
        times: 1,
        title: 'Reliance on Allah',
        arabic:
            'حَسْبِيَ اللَّهُ لاَ إِلَهَ إِلاَّ هُوَ عَلَيْهِ تَوَكَّلْتُ وَهُوَ رَبُّ الْعَرْشِ الْعَظِيمِ',
        transliteration:
            'Hasbiyallahu la ilaha illa huwa \'alayhi tawakkaltu wa huwa rabbul-\'arshil-\'adhim',
        translation:
            'Allah is sufficient for me. There is no god but Him. In Him I put my trust. He is the Lord of the Magnificent Throne.',
        urduTranslation:
            'اللہ مجھے کافی ہے، اس کے سوا کوئی معبود نہیں۔ اسی پر میں نے بھروسہ کیا، وہ عظیم عرش کا رب ہے۔',
        reference: 'Quran 9:129'),

    Dua(
        id: 'a4',
        category: 'anxiety',
        times: 1,
        title: 'Opening the Heart',
        arabic: 'رَبِّ اشْرَحْ لِي صَدْرِي وَيَسِّرْ لِي أَمْرِي',
        transliteration: 'Rabbish-rah li sadri wa yassir li amri',
        translation:
            'My Lord, expand for me my breast and ease for me my task.',
        urduTranslation:
            'اے میرے رب! میرا سینہ کھول دے اور میرے معاملے کو آسان کر دے۔',
        reference: 'Quran 20:25-26'),

    Dua(
        id: 'a5',
        category: 'anxiety',
        times: 1,
        title: 'When Overwhelmed',
        arabic:
            'اللَّهُمَّ لاَ سَهْلَ إِلاَّ مَا جَعَلْتَهُ سَهْلاً وَأَنتَ تَجْعَلُ الْحَزْنَ إِذَا شِئتَ سَهْلاً',
        transliteration:
            'Allahumma la sahla illa ma ja\'altahu sahlan wa anta taj\'alul-hazna idha shi\'ta sahla',
        translation:
            'O Allah, nothing is easy except what You make easy, and You can make difficulty easy when You will.',
        urduTranslation:
            'اے اللہ! کوئی چیز آسان نہیں مگر جسے تو آسان بنا دے، اور تو مشکل کو بھی آسان بنا سکتا ہے جب چاہے۔',
        reference: 'Ibn Hibban 3/255'),

    // ── RAIN (3) ──────────────────────────────────────────────
    Dua(
        id: 'r1',
        category: 'rain',
        times: 1,
        title: 'When it Rains',
        arabic: 'اللَّهُمَّ صَيِّباً نَافِعاً',
        transliteration: 'Allahumma sayyiban nafi\'a',
        translation: 'O Allah, [bring us] beneficial rain.',
        urduTranslation: 'اے اللہ! نفع بخش بارش برسا۔',
        reference: 'Bukhari 1032'),

    Dua(
        id: 'r2',
        category: 'rain',
        times: 1,
        title: 'When Raining Hard',
        arabic: 'اللَّهُمَّ حَوَالَيْنَا وَلاَ عَلَيْنَا',
        transliteration: 'Allahumma hawalaina wa la \'alayna',
        translation: 'O Allah, around us and not upon us.',
        urduTranslation: 'اے اللہ! ہمارے اردگرد بارش ہو، ہم پر نہیں۔',
        reference: 'Bukhari 1013'),

    Dua(
        id: 'r3',
        category: 'rain',
        times: 1,
        title: 'After Rain',
        arabic: 'مُطِرْنَا بِفَضْلِ اللَّهِ وَرَحْمَتِهِ',
        transliteration: 'Mutirna bifadlillahi wa rahmatih',
        translation: 'We have been given rain by the grace and mercy of Allah.',
        urduTranslation: 'ہم پر اللہ کے فضل اور رحمت سے بارش ہوئی۔',
        reference: 'Bukhari 846'),

    // ── PARENTS (4) ───────────────────────────────────────────
    Dua(
        id: 'par1',
        category: 'parents',
        times: 1,
        title: 'Dua for Living Parents',
        arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيراً',
        transliteration: 'Rabbir-hamhuma kama rabbayani saghira',
        translation:
            'My Lord, have mercy upon them as they brought me up [when I was] small.',
        urduTranslation:
            'اے میرے رب! ان پر رحم کر جیسا کہ انہوں نے مجھے چھوٹا پالا۔',
        reference: 'Quran 17:24'),

    Dua(
        id: 'par2',
        category: 'parents',
        times: 1,
        title: 'Dua for Deceased Parents',
        arabic:
            'اللَّهُمَّ اغْفِرْ لِي وَلِوَالِدَيَّ وَارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيراً',
        transliteration:
            'Allahummaghfir li wa li-walidayya warhamhuma kama rabbayani saghira',
        translation:
            'O Allah, forgive me and my parents and have mercy on them as they raised me when I was young.',
        urduTranslation:
            'اے اللہ! مجھے اور میرے والدین کو بخش دے اور ان پر رحم فرما جیسا کہ انہوں نے مجھے چھوٹا پالا۔',
        reference: 'Abu Dawud 1512'),

    Dua(
        id: 'par3',
        category: 'parents',
        times: 1,
        title: 'Supplication for Parents',
        arabic:
            'رَبِّ اغْفِرْ لِي وَلِوَالِدَيَّ رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيراً',
        transliteration:
            'Rabbigh-fir li wa li-walidayya Rabbir-hamhuma kama rabbayani saghira',
        translation:
            'My Lord! Forgive me and my parents. My Lord! Have mercy on them as they brought me up when I was young.',
        urduTranslation:
            'اے میرے رب! مجھے اور میرے والدین کو بخش دے۔ اے میرے رب! ان پر رحم کر جیسا کہ انہوں نے مجھے چھوٹا پالا۔',
        reference: 'Quran 17:24'),

    Dua(
        id: 'par4',
        category: 'parents',
        times: 1,
        title: 'Gift of Sadaqah Jariyah',
        arabic:
            'اللَّهُمَّ اغْفِرْ لِأَبِي وَأُمِّي وَابْعَثْهُمَا فِي عِبَادِكَ الصَّالِحِينَ',
        transliteration:
            'Allahummaghfir li-abi wa ummi wab\'athuma fi \'ibadikasalihin',
        translation:
            'O Allah, forgive my father and my mother, and resurrect them among Your righteous servants.',
        urduTranslation:
            'اے اللہ! میرے باپ اور ماں کو بخش دے اور انہیں اپنے نیک بندوں میں اٹھا۔',
        reference: 'Ibn Majah 3660'),
  ];

  // ── Getters ───────────────────────────────────────────────
  List<Dua> get _filtered {
    var list = _allDuas.where((d) {
      final catOk = _cats[_selectedCat].id == 'all' ||
          d.category == _cats[_selectedCat].id;
      final favOk = !_favsOnly || _favorites.contains(d.id);
      final q = _searchCtrl.text.toLowerCase();
      final srchOk = q.isEmpty ||
          d.title.toLowerCase().contains(q) ||
          d.arabic.contains(q) ||
          d.translation.toLowerCase().contains(q) ||
          d.urduTranslation.contains(q);
      return catOk && favOk && srchOk;
    }).toList();
    return list;
  }

  // ── Today's dua of the day ────────────────────────────────
  Dua get _duaOfDay => _allDuas[DateTime.now().dayOfYear % _allDuas.length];

  // ══════════════════════════════════════════════════════════
  // LIFECYCLE
  // ══════════════════════════════════════════════════════════
  @override
  void initState() {
    super.initState();

    _glowCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1800))
      ..repeat(reverse: true);
    _glow = Tween<double>(begin: .3, end: 1.0)
        .animate(CurvedAnimation(parent: _glowCtrl, curve: Curves.easeInOut));

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _initHive();
  }

  Future<void> _initHive() async {
    _box = await Hive.openBox(_kBox);
    _resetDailyIfNeeded();
    _loadPrefs();
    if (mounted) setState(() => _hiveReady = true);
  }

  void _resetDailyIfNeeded() {
    final today = _todayStr();
    final last = _box.get(_kLastDate, defaultValue: '') as String;
    if (last != today) {
      _box.put(_kReadToday, <String>[]);
      _box.put(_kLastDate, today);
    }
  }

  void _loadPrefs() {
    final favList =
        (_box.get(_kFavs, defaultValue: <String>[]) as List).cast<String>();
    final readList = (_box.get(_kReadToday, defaultValue: <String>[]) as List)
        .cast<String>();
    _favorites = favList.toSet();
    _readToday = readList.toSet();
  }

  String _todayStr() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _glowCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════
  // ACTIONS — Real functionality
  // ══════════════════════════════════════════════════════════

  /// Favorite toggle — persisted in Hive
  void _toggleFav(String id) {
    setState(() {
      _favorites.contains(id) ? _favorites.remove(id) : _favorites.add(id);
    });
    _box.put(_kFavs, _favorites.toList());
  }

  /// Mark dua as read — persisted in Hive
  void _markRead(String id) {
    if (_readToday.contains(id)) return;
    setState(() => _readToday.add(id));
    _box.put(_kReadToday, _readToday.toList());
  }

  /// Copy arabic + translation to clipboard
  void _copyDua(Dua dua) {
    final text =
        '${dua.arabic}\n\n${dua.transliteration}\n\n${dua.translation}\n\n${dua.urduTranslation}\n\n— ${dua.reference}';
    Clipboard.setData(ClipboardData(text: text));
    _showSnack('📋 Dua clipboard mein copy ho gayi!', AppColors.asr);
    _markRead(dua.id);
  }

  /// Share via system share sheet
  /// If share_plus is installed: Share.share(text);
  /// Otherwise shows a copy+snackbar fallback
  void _shareDua(Dua dua) {
    final text = '🤲 ${dua.title}\n\n'
        '${dua.arabic}\n\n'
        '${dua.transliteration}\n\n'
        '📖 ${dua.translation}\n\n'
        '🇵🇰 ${dua.urduTranslation}\n\n'
        '📚 Reference: ${dua.reference}\n\n'
        'Shared from Deen Connect 🕌';

    // ── If share_plus is available, uncomment:
    // Share.share(text, subject: dua.title);
    // return;

    // ── Fallback: copy to clipboard
    Clipboard.setData(ClipboardData(text: text));
    _showSnack('🔗 Share text copy ho gaya — paste karen!', AppColors.gold);
    _markRead(dua.id);
  }

  /// Listen placeholder — shows info
  void _listenDua(Dua dua) {
    _showSnack('🔊 Audio feature jald aa raha hai!', AppColors.fajr);
  }

  void _showSnack(String msg, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content:
          Text(msg, style: const TextStyle(color: Colors.white, fontSize: 13)),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      duration: const Duration(seconds: 2),
    ));
  }

  // ══════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHeader(),
          SliverToBoxAdapter(child: _buildDailyTracker()),
          SliverToBoxAdapter(child: _buildDuaOfDay()),
          SliverToBoxAdapter(child: _buildCategoryRow()),
          SliverToBoxAdapter(child: _buildListHeader()),
          if (_filtered.isEmpty)
            _buildEmpty()
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => _DuaCard(
                  dua: _filtered[i],
                  isFav: _favorites.contains(_filtered[i].id),
                  isRead: _readToday.contains(_filtered[i].id),
                  onFav: () => _toggleFav(_filtered[i].id),
                  onCopy: () => _copyDua(_filtered[i]),
                  onShare: () => _shareDua(_filtered[i]),
                  onListen: () => _listenDua(_filtered[i]),
                  onRead: () => _markRead(_filtered[i].id),
                ),
                childCount: _filtered.length,
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────────
  Widget _buildHeader() => SliverAppBar(
        backgroundColor: AppColors.darkBg,
        expandedHeight: 200,
        pinned: true,
        floating: false,
        surfaceTintColor: Colors.transparent,
        flexibleSpace: FlexibleSpaceBar(
          collapseMode: CollapseMode.parallax,
          background: AnimatedBuilder(
            animation: _glow,
            builder: (_, __) => Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF1C1200),
                    AppColors.darkBg,
                    AppColors.gold.withOpacity(.04 * _glow.value),
                  ],
                ),
              ),
              child: Stack(children: [
                // Gold ambient glow
                Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 160,
                    child: Container(
                        decoration: BoxDecoration(
                            gradient: RadialGradient(
                                center: const Alignment(-.4, -.5),
                                radius: .8,
                                colors: [
                          AppColors.gold.withOpacity(.08 * _glow.value),
                          Colors.transparent,
                        ])))),
                // Content
                SafeArea(
                    child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Text('🤲', style: TextStyle(fontSize: 28)),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                              Text('Daily Duas & Azkar',
                                  style: TextStyles.bodyLargeDark.copyWith(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 20)),
                              const Text('الأذكار اليومية',
                                  style: TextStyle(
                                      fontFamily: 'AlMajeed',
                                      fontSize: 13,
                                      color: AppColors.gold,
                                      height: 1.5)),
                            ])),
                        // Favorites toggle
                        GestureDetector(
                          onTap: () => setState(() => _favsOnly = !_favsOnly),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: _favsOnly
                                    ? AppColors.error.withOpacity(.2)
                                    : AppColors.darkBgCard,
                                border: Border.all(
                                    color: _favsOnly
                                        ? AppColors.error.withOpacity(.5)
                                        : AppColors.darkBorder)),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              Icon(
                                  _favsOnly
                                      ? Icons.favorite_rounded
                                      : Icons.favorite_border_rounded,
                                  size: 14,
                                  color: _favsOnly
                                      ? AppColors.error
                                      : AppColors.darkTextMuted),
                              const SizedBox(width: 5),
                              Text(_favsOnly ? 'Saved' : 'Saved',
                                  style: TextStyles.label.copyWith(
                                      color: _favsOnly
                                          ? AppColors.error
                                          : AppColors.darkTextMuted,
                                      fontSize: 10)),
                            ]),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 16),
                      // Search bar
                      Container(
                        height: 44,
                        decoration: BoxDecoration(
                            color: AppColors.darkBgCard,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.darkBorder)),
                        child: Row(children: [
                          const SizedBox(width: 14),
                          const Icon(Icons.search_rounded,
                              size: 18, color: AppColors.darkTextMuted),
                          const SizedBox(width: 10),
                          Expanded(
                              child: TextField(
                            controller: _searchCtrl,
                            onChanged: (_) => setState(() {}),
                            style: TextStyles.bodySmallDark
                                .copyWith(color: AppColors.darkTextPrimary),
                            cursorColor: AppColors.gold,
                            decoration: InputDecoration(
                              hintText: 'Duas dhundho…',
                              hintStyle: TextStyles.bodySmallDark
                                  .copyWith(color: AppColors.darkTextMuted),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                            ),
                          )),
                          if (_searchCtrl.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                              child: const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: Icon(Icons.close_rounded,
                                    size: 16, color: AppColors.darkTextMuted),
                              ),
                            ),
                        ]),
                      ),
                    ],
                  ),
                )),
              ]),
            ),
          ),
        ),
      );

  // ── DAILY TRACKER ─────────────────────────────────────────
  Widget _buildDailyTracker() {
    final total = _readToday.length;
    const target = 10; // daily goal
    final pct = (total / target).clamp(0.0, 1.0);

    return AnimatedBuilder(
      animation: _glow,
      builder: (_, __) => Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
                begin: const Alignment(-1, -.8),
                end: const Alignment(1, .8),
                colors: [
                  AppColors.gold.withOpacity(.14),
                  AppColors.darkBgCard,
                  AppColors.gold.withOpacity(.06),
                ]),
            border: Border.all(color: AppColors.gold.withOpacity(.38)),
            boxShadow: [
              BoxShadow(
                  color: AppColors.gold.withOpacity(.06 * _glow.value),
                  blurRadius: 18)
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Text('📊', style: TextStyle(fontSize: 18)),
            const SizedBox(width: 10),
            Expanded(
                child: Text('Aaj ki Tracker',
                    style: TextStyles.bodyMediumDark
                        .copyWith(fontWeight: FontWeight.w800))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: total >= target
                      ? AppColors.asr.withOpacity(.2)
                      : AppColors.gold.withOpacity(.15),
                  border: Border.all(
                      color: total >= target
                          ? AppColors.asr.withOpacity(.5)
                          : AppColors.gold.withOpacity(.4))),
              child: Text(total >= target ? '🏆 Goal!' : '$total / $target',
                  style: TextStyles.label.copyWith(
                      color: total >= target ? AppColors.asr : AppColors.gold,
                      fontWeight: FontWeight.w900,
                      fontSize: 11)),
            ),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Text('$total',
                        style: TextStyles.goldLarge
                            .copyWith(fontSize: 32, height: 1)),
                    const SizedBox(width: 6),
                    Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text('duas parhi',
                            style: TextStyles.bodySmallDark
                                .copyWith(color: AppColors.darkTextMuted))),
                  ]),
                  const SizedBox(height: 3),
                  Text('aaj ke din',
                      style: TextStyles.label.copyWith(
                          color: AppColors.darkTextMuted, fontSize: 9)),
                ])),
            const SizedBox(width: 16),
            SizedBox(
              width: 60,
              height: 60,
              child: Stack(alignment: Alignment.center, children: [
                CircularProgressIndicator(
                  value: pct,
                  strokeWidth: 5,
                  backgroundColor: AppColors.darkBorder,
                  valueColor: AlwaysStoppedAnimation(
                      total >= target ? AppColors.asr : AppColors.gold),
                ),
                Text('${(pct * 100).round()}%',
                    style: TextStyles.label.copyWith(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w900,
                        fontSize: 10)),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 5,
              backgroundColor: AppColors.darkBorder,
              valueColor: AlwaysStoppedAnimation(
                  total >= target ? AppColors.asr : AppColors.gold),
            ),
          ),
          const SizedBox(height: 8),
          Text(
              total == 0
                  ? 'Abhi koi dua nahi parhi — bismillah karo! 🤲'
                  : total < target
                      ? '${target - total} aur duas parh ke daily goal complete karo!'
                      : 'MashaAllah! Aaj ka goal complete ho gaya! 🎉',
              style: TextStyles.bodySmallDark.copyWith(
                  color:
                      total >= target ? AppColors.asr : AppColors.darkTextMuted,
                  fontSize: 11,
                  height: 1.4)),
        ]),
      ),
    );
  }

  // ── DUA OF THE DAY ────────────────────────────────────────
  Widget _buildDuaOfDay() {
    final d = _duaOfDay;
    return AnimatedBuilder(
      animation: _glow,
      builder: (_, __) => Container(
        margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1C1000),
                  const Color(0xFF251800),
                  AppColors.gold.withOpacity(.08 * _glow.value),
                ]),
            border: Border.all(color: AppColors.gold.withOpacity(.45)),
            boxShadow: [
              BoxShadow(
                  color: AppColors.gold.withOpacity(.1 * _glow.value),
                  blurRadius: 24)
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(children: [
              Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.gold.withOpacity(.15),
                      border:
                          Border.all(color: AppColors.gold.withOpacity(.3))),
                  child: const Center(
                      child: Text('⭐', style: TextStyle(fontSize: 16)))),
              const SizedBox(width: 10),
              Expanded(
                  child: Text('Dua of the Day',
                      style: TextStyles.bodyMediumDark.copyWith(
                          color: AppColors.gold, fontWeight: FontWeight.w800))),
              Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: AppColors.darkBgGold,
                      border: Border.all(color: AppColors.darkBorderGold)),
                  child: Text(d.reference,
                      style: TextStyles.label
                          .copyWith(color: AppColors.gold, fontSize: 9))),
            ]),
          ),
          // Arabic
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  color: AppColors.darkBgGold,
                  border: Border.all(color: AppColors.darkBorderGold)),
              child: Text(d.arabic,
                  style: const TextStyle(
                      fontFamily: 'AlMajeed',
                      fontSize: 22,
                      color: AppColors.goldLight,
                      height: 2.0),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center),
            ),
          ),
          // Translation
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
            child: Text('"${d.translation}"',
                style: TextStyles.bodySmallDark.copyWith(
                    color: AppColors.darkTextSecondary,
                    fontStyle: FontStyle.italic,
                    height: 1.6)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
            child: Text(d.urduTranslation,
                style: const TextStyle(
                    fontFamily: 'Nastaliq',
                    fontSize: 13,
                    color: AppColors.darkTextSecondary,
                    height: 1.8),
                textDirection: TextDirection.rtl),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _topActionBtn('📋 Copy', AppColors.asr, () => _copyDua(d)),
                  _topActionBtn('🔗 Share', AppColors.gold, () => _shareDua(d)),
                  _topActionBtn(
                      '🔊 Listen', AppColors.fajr, () => _listenDua(d)),
                  _topActionBtn('✅ Read', AppColors.maghrib, () {
                    _markRead(d.id);
                    _showSnack(
                        '✅ Dua parhi gayi — tracker update!', AppColors.asr);
                  }),
                ]),
          ),
        ]),
      ),
    );
  }

  Widget _topActionBtn(String label, Color c, VoidCallback fn) =>
      GestureDetector(
        onTap: fn,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: c.withOpacity(.14),
              border: Border.all(color: c.withOpacity(.35))),
          child: Text(label,
              style: TextStyles.label.copyWith(
                  color: c, fontWeight: FontWeight.w700, fontSize: 10)),
        ),
      );

  // ── CATEGORY ROW ──────────────────────────────────────────
  Widget _buildCategoryRow() =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
          child: Text('Categories',
              style: TextStyles.bodyMediumDark
                  .copyWith(fontWeight: FontWeight.w800, fontSize: 16)),
        ),
        SizedBox(
          height: 88,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _cats.length,
            itemBuilder: (_, i) {
              final cat = _cats[i];
              final active = i == _selectedCat;
              final count = _allDuas
                  .where((d) => cat.id == 'all' || d.category == cat.id)
                  .length;

              return GestureDetector(
                onTap: () => setState(() => _selectedCat = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 78,
                  margin: EdgeInsets.only(right: i < _cats.length - 1 ? 10 : 0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: active
                        ? LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                                cat.color.withOpacity(.3),
                                cat.color.withOpacity(.12)
                              ])
                        : null,
                    color: active ? null : AppColors.darkBgCard,
                    border: Border.all(
                        color: active
                            ? cat.color.withOpacity(.6)
                            : AppColors.darkBorder,
                        width: active ? 1.5 : 1),
                    boxShadow: active
                        ? [
                            BoxShadow(
                                color: cat.color.withOpacity(.2),
                                blurRadius: 12)
                          ]
                        : null,
                  ),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(cat.emoji, style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 4),
                        Text(cat.title,
                            style: TextStyles.label.copyWith(
                                color: active
                                    ? cat.color
                                    : AppColors.darkTextMuted,
                                fontSize: 9,
                                fontWeight: FontWeight.w700),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 2),
                        Text('$count',
                            style: TextStyles.label.copyWith(
                                color: active
                                    ? cat.color.withOpacity(.7)
                                    : AppColors.darkTextMuted,
                                fontSize: 8)),
                      ]),
                ),
              );
            },
          ),
        ),
      ]);

  // ── LIST HEADER ───────────────────────────────────────────
  Widget _buildListHeader() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Row(children: [
          Text(_cats[_selectedCat].title,
              style: TextStyles.bodyMediumDark
                  .copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(width: 8),
          Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppColors.darkBgCard,
                  border: Border.all(color: AppColors.darkBorder)),
              child: Text('${_filtered.length}',
                  style: TextStyles.label.copyWith(
                      color: AppColors.gold,
                      fontWeight: FontWeight.w900,
                      fontSize: 10))),
        ]),
      );

  // ── EMPTY STATE ───────────────────────────────────────────
  Widget _buildEmpty() => SliverFillRemaining(
        child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🔍', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 16),
          Text('Koi dua nahi mili',
              style: TextStyles.bodyMediumDark
                  .copyWith(color: AppColors.darkTextMuted)),
        ])),
      );
}

// ═══════════════════════════════════════════════════════════════════
// DUA CARD
// ═══════════════════════════════════════════════════════════════════
class _DuaCard extends StatefulWidget {
  final Dua dua;
  final bool isFav, isRead;
  final VoidCallback onFav, onCopy, onShare, onListen, onRead;

  const _DuaCard({
    required this.dua,
    required this.isFav,
    required this.isRead,
    required this.onFav,
    required this.onCopy,
    required this.onShare,
    required this.onListen,
    required this.onRead,
  });

  @override
  State<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends State<_DuaCard> {
  bool _expanded = false;
  bool _showUrdu = false;

  Color get _catColor {
    switch (widget.dua.category) {
      case 'morning':
        return AppColors.fajr;
      case 'evening':
        return AppColors.isha;
      case 'sleep':
        return const Color(0xFF8060C0);
      case 'prayer':
        return AppColors.asr;
      case 'food':
        return AppColors.maghrib;
      case 'travel':
        return AppColors.fajr;
      case 'quranic':
        return AppColors.asr;
      case 'wudu':
        return AppColors.fajr;
      case 'anxiety':
        return AppColors.maghrib;
      case 'rain':
        return AppColors.fajr;
      case 'parents':
        return const Color(0xFFCC5080);
      default:
        return AppColors.gold;
    }
  }

  String get _catLabel {
    switch (widget.dua.category) {
      case 'morning':
        return '🌅 Morning';
      case 'evening':
        return '🌙 Evening';
      case 'sleep':
        return '😴 Sleep';
      case 'prayer':
        return '🕌 Prayer';
      case 'food':
        return '🍽️ Food';
      case 'travel':
        return '✈️ Travel';
      case 'quranic':
        return '📖 Quranic';
      case 'wudu':
        return '💧 Wudu';
      case 'anxiety':
        return '🫀 Anxiety';
      case 'rain':
        return '🌧️ Rain';
      case 'parents':
        return '❤️ Parents';
      default:
        return '🤲 General';
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _expanded = !_expanded);
        if (_expanded) widget.onRead();
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: AppColors.darkBgCard,
            border: Border.all(
                color: widget.isRead
                    ? AppColors.asr.withOpacity(.25)
                    : AppColors.darkBorder),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(.3), blurRadius: 8)
            ]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // ── Collapsed header ────────────────────────────
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Read indicator
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 4,
                height: 48,
                margin: const EdgeInsets.only(right: 12, top: 2),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: widget.isRead
                        ? AppColors.asr
                        : _catColor.withOpacity(.5)),
              ),

              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Expanded(
                          child: Text(widget.dua.title,
                              style: TextStyles.bodyMediumDark.copyWith(
                                  fontWeight: FontWeight.w800, fontSize: 15),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 6),
                    Row(children: [
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: _catColor.withOpacity(.12),
                              border:
                                  Border.all(color: _catColor.withOpacity(.3))),
                          child: Text(_catLabel,
                              style: TextStyles.label
                                  .copyWith(color: _catColor, fontSize: 9))),
                      if (widget.dua.times > 1) ...[
                        const SizedBox(width: 6),
                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.gold.withOpacity(.1),
                                border: Border.all(
                                    color: AppColors.gold.withOpacity(.3))),
                            child: Text('🔁 ${widget.dua.times}x',
                                style: TextStyles.label.copyWith(
                                    color: AppColors.gold, fontSize: 9))),
                      ],
                      if (widget.isRead) ...[
                        const SizedBox(width: 6),
                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.asr.withOpacity(.1),
                                border: Border.all(
                                    color: AppColors.asr.withOpacity(.3))),
                            child: Text('✅ Parhi',
                                style: TextStyles.label.copyWith(
                                    color: AppColors.asr, fontSize: 9))),
                      ],
                    ]),
                  ])),

              // Right: fav + expand
              Column(children: [
                GestureDetector(
                  onTap: widget.onFav,
                  child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isFav
                              ? AppColors.error.withOpacity(.15)
                              : AppColors.darkBgCardUp),
                      child: Icon(
                          widget.isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 16,
                          color: widget.isFav
                              ? AppColors.error
                              : AppColors.darkTextMuted)),
                ),
                const SizedBox(height: 6),
                AnimatedRotation(
                    turns: _expanded ? .5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down_rounded,
                        size: 20, color: AppColors.darkTextMuted)),
              ]),
            ]),
          ),

          // Arabic preview (always visible)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Text(
              widget.dua.arabic,
              style: const TextStyle(
                  fontFamily: 'AlMajeed',
                  fontSize: 18,
                  color: AppColors.goldLight,
                  height: 1.9),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              maxLines: _expanded ? null : 2,
              overflow: _expanded ? null : TextOverflow.ellipsis,
            ),
          ),

          // ── EXPANDED content ────────────────────────────
          if (_expanded) ...[
            // Translation toggle card
            GestureDetector(
              onTap: () => setState(() => _showUrdu = !_showUrdu),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: AppColors.darkBgCardUp,
                    border: Border.all(
                        color: _showUrdu
                            ? AppColors.asr.withOpacity(.3)
                            : AppColors.darkBorder)),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Expanded(
                            child: Text(
                                _showUrdu ? 'اردو ترجمہ' : 'Translation',
                                style: TextStyles.label.copyWith(
                                    color: _showUrdu
                                        ? AppColors.asr
                                        : AppColors.gold,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10))),
                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: AppColors.darkBgCard,
                                border:
                                    Border.all(color: AppColors.darkBorder)),
                            child: Text(_showUrdu ? 'EN' : 'اردو',
                                style: TextStyles.label.copyWith(
                                    color: AppColors.darkTextMuted,
                                    fontSize: 9))),
                      ]),
                      const SizedBox(height: 8),
                      Text(
                        _showUrdu
                            ? widget.dua.urduTranslation
                            : widget.dua.translation,
                        style: _showUrdu
                            ? const TextStyle(
                                fontFamily: 'Nastaliq',
                                fontSize: 13,
                                color: AppColors.darkTextSecondary,
                                height: 1.8)
                            : TextStyles.bodySmallDark.copyWith(
                                color: AppColors.darkTextSecondary,
                                height: 1.6),
                        textDirection:
                            _showUrdu ? TextDirection.rtl : TextDirection.ltr,
                      ),
                      if (!_showUrdu) ...[
                        const SizedBox(height: 8),
                        Text(widget.dua.transliteration,
                            style: TextStyles.bodySmallDark.copyWith(
                                color: AppColors.darkTextMuted,
                                fontStyle: FontStyle.italic,
                                fontSize: 12,
                                height: 1.5)),
                      ],
                    ]),
              ),
            ),

            // Reference + Action buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(children: [
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColors.darkBgCardUp,
                        border: Border.all(color: AppColors.darkBorder)),
                    child: Text('📚 ${widget.dua.reference}',
                        style: TextStyles.label.copyWith(
                            color: AppColors.darkTextMuted, fontSize: 9))),
                const Spacer(),
                // Action buttons
                _cardBtn(
                    Icons.volume_up_rounded, AppColors.fajr, widget.onListen),
                const SizedBox(width: 8),
                _cardBtn(Icons.share_rounded, AppColors.gold, widget.onShare),
                const SizedBox(width: 8),
                _cardBtn(Icons.copy_rounded, AppColors.asr, widget.onCopy),
                const SizedBox(width: 8),
                _cardBtn(Icons.check_circle_outline_rounded, AppColors.maghrib,
                    () {
                  widget.onRead();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('✅ Tracker update ho gaya!',
                        style: TextStyle(color: Colors.white)),
                    backgroundColor: AppColors.asr,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    duration: const Duration(seconds: 2),
                  ));
                }),
              ]),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _cardBtn(IconData icon, Color c, VoidCallback fn) => GestureDetector(
        onTap: fn,
        child: Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.withOpacity(.12),
                border: Border.all(color: c.withOpacity(.3))),
            child: Icon(icon, size: 15, color: c)),
      );
}

// ── Date extension ────────────────────────────────────────
extension on DateTime {
  int get dayOfYear {
    return difference(DateTime(year, 1, 1)).inDays;
  }
}
