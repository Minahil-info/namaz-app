import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';

// ── Font constants ──────────────────────────────────────────────────────────
const _kAr = 'AlMajeed'; // Arabic font
const _kUr = 'Nastaliq'; // Urdu / Nastaliq font

class AllahName {
  final int id;
  final String arabic;
  final String transliteration;
  final String meaning;
  final String urduTranslation;
  final String benefit;

  AllahName({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.urduTranslation,
    required this.benefit,
  });
}

class ProphetName {
  final int id;
  final String arabic;
  final String transliteration;
  final String meaning;
  final String urduTranslation;
  final String details;

  ProphetName({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.meaning,
    required this.urduTranslation,
    required this.details,
  });
}

class AllahNamesScreen extends StatefulWidget {
  const AllahNamesScreen({super.key});

  @override
  State<AllahNamesScreen> createState() => _AllahNamesScreenState();
}

class _AllahNamesScreenState extends State<AllahNamesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedIndex = 0;

  final List<AllahName> allahNames = [
    AllahName(
      id: 1,
      arabic: "ٱلرَّحْمَٰنُ",
      transliteration: "Ar-Rahman",
      meaning: "The Most Merciful",
      urduTranslation: "نہایت مہربان",
      benefit: "100 مرتبہ پڑھنے سے دل کی سختی دور ہوتی ہے",
    ),
    AllahName(
      id: 2,
      arabic: "ٱلرَّحِيمُ",
      transliteration: "Ar-Raheem",
      meaning: "The Most Kind",
      urduTranslation: "نہایت رحم کرنے والا",
      benefit: "صبح شام 100 مرتبہ پڑھنے سے رزق میں برکت ہوتی ہے",
    ),
    AllahName(
      id: 3,
      arabic: "ٱلْمَلِكُ",
      transliteration: "Al-Malik",
      meaning: "The Sovereign Lord",
      urduTranslation: "بادشاہ",
      benefit: "ہر نماز کے بعد پڑھنے سے عزت و مقام ملتا ہے",
    ),
    AllahName(
      id: 4,
      arabic: "ٱلْقُدُّوسُ",
      transliteration: "Al-Quddus",
      meaning: "The Holy",
      urduTranslation: "پاک",
      benefit: "100 مرتبہ پڑھنے سے دل کی بیماریاں دور ہوتی ہیں",
    ),
    AllahName(
      id: 5,
      arabic: "ٱلسَّلَامُ",
      transliteration: "As-Salam",
      meaning: "The Source of Peace",
      urduTranslation: "سلامتی دینے والا",
      benefit: "160 مرتبہ پڑھنے سے بیماریوں سے شفا ملتی ہے",
    ),
    AllahName(
      id: 6,
      arabic: "ٱلْمُؤْمِنُ",
      transliteration: "Al-Mu'min",
      meaning: "The Guardian of Faith",
      urduTranslation: "ایمان دینے والا",
      benefit: "630 مرتبہ پڑھنے سے خوف و خطرات دور ہوتے ہیں",
    ),
    AllahName(
      id: 7,
      arabic: "ٱلْمُهَيْمِنُ",
      transliteration: "Al-Muhaymin",
      meaning: "The Protector",
      urduTranslation: "محافظ",
      benefit: "سوتے وقت پڑھنے سے حفاظت رہتی ہے",
    ),
    AllahName(
      id: 8,
      arabic: "ٱلْعَزِيزُ",
      transliteration: "Al-Aziz",
      meaning: "The Mighty",
      urduTranslation: "غالب",
      benefit: "40 دن تک 41 مرتبہ پڑھنے سے بے نیازی حاصل ہوتی ہے",
    ),
    AllahName(
      id: 9,
      arabic: "ٱلْجَبَّارُ",
      transliteration: "Al-Jabbar",
      meaning: "The Compeller",
      urduTranslation: "زبردست",
      benefit: "مصیبت کے وقت پڑھنے سے آرام ملتا ہے",
    ),
    AllahName(
      id: 10,
      arabic: "ٱلْمُتَكَبِّرُ",
      transliteration: "Al-Mutakabbir",
      meaning: "The Majestic",
      urduTranslation: "بڑائی والا",
      benefit: "بکثرت پڑھنے سے تکبر سے بچاؤ ہوتا ہے",
    ),
    AllahName(
      id: 11,
      arabic: "ٱلْخَالِقُ",
      transliteration: "Al-Khaliq",
      meaning: "The Creator",
      urduTranslation: "پیدا کرنے والا",
      benefit: "100 مرتبہ پڑھنے سے تخلیقی صلاحیتیں بڑھتی ہیں",
    ),
    AllahName(
      id: 12,
      arabic: "ٱلْبَارِئُ",
      transliteration: "Al-Bari'",
      meaning: "The Evolver",
      urduTranslation: "وجود میں لانے والا",
      benefit: "ہر کام سے پہلے پڑھنے میں برکت ہوتی ہے",
    ),
    AllahName(
      id: 13,
      arabic: "ٱلْمُصَوِّرُ",
      transliteration: "Al-Musawwir",
      meaning: "The Fashioner",
      urduTranslation: "صورت بنانے والا",
      benefit: "بچے کی پیدائش پر پڑھنے سے بچہ خوبصورت ہوتا ہے",
    ),
    AllahName(
      id: 14,
      arabic: "ٱلْغَفَّارُ",
      transliteration: "Al-Ghaffar",
      meaning: "The Constant Forgiver",
      urduTranslation: "بہت بخشنے والا",
      benefit: "100 مرتبہ پڑھنے سے گناہ معاف ہوتے ہیں",
    ),
    AllahName(
      id: 15,
      arabic: "ٱلْقَهَّارُ",
      transliteration: "Al-Qahhar",
      meaning: "The All-Prevailing One",
      urduTranslation: "سب پر غالب",
      benefit: "دشمن پر غلبہ کے لیے پڑھیں",
    ),
    AllahName(
      id: 16,
      arabic: "ٱلْوَهَّابُ",
      transliteration: "Al-Wahhab",
      meaning: "The Supreme Bestower",
      urduTranslation: "دینے والا",
      benefit: "3 دن تک 100 مرتبہ پڑھنے سے حاجت پوری ہوتی ہے",
    ),
    AllahName(
      id: 17,
      arabic: "ٱلرَّزَّاقُ",
      transliteration: "Ar-Razzaq",
      meaning: "The Provider",
      urduTranslation: "رزق دینے والا",
      benefit: "صبح شام پڑھنے سے رزق میں کشادگی ہوتی ہے",
    ),
    AllahName(
      id: 18,
      arabic: "ٱلْفَتَّاحُ",
      transliteration: "Al-Fattah",
      meaning: "The Opener",
      urduTranslation: "کھولنے والا",
      benefit: "مشکل کشائی کے لیے 71 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 19,
      arabic: "ٱلْعَلِيمُ",
      transliteration: "Al-Alim",
      meaning: "The All-Knowing One",
      urduTranslation: "جاننے والا",
      benefit: "علم میں اضافہ کے لیے پڑھیں",
    ),
    AllahName(
      id: 20,
      arabic: "ٱلْقَابِضُ",
      transliteration: "Al-Qabid",
      meaning: "The Withholder",
      urduTranslation: "تنگ کرنے والا",
      benefit: "فضول خرچی سے بچنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 21,
      arabic: "ٱلْبَاسِطُ",
      transliteration: "Al-Basit",
      meaning: "The Extender",
      urduTranslation: "کشادگی دینے والا",
      benefit: "تنگدستی دور کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 22,
      arabic: "ٱلْخَافِضُ",
      transliteration: "Al-Khafid",
      meaning: "The Abaser",
      urduTranslation: "پست کرنے والا",
      benefit: "دشمن کے مقابلے کے لیے پڑھیں",
    ),
    AllahName(
      id: 23,
      arabic: "ٱلرَّافِعُ",
      transliteration: "Ar-Rafi'",
      meaning: "The Exalter",
      urduTranslation: "بلند کرنے والا",
      benefit: "عزت و رفعت کے لیے پڑھیں",
    ),
    AllahName(
      id: 24,
      arabic: "ٱلْمُعِزُّ",
      transliteration: "Al-Mu'izz",
      meaning: "The Giver of Honor",
      urduTranslation: "عزت دینے والا",
      benefit: "ہر دن 140 مرتبہ پڑھنے سے عزت ملتی ہے",
    ),
    AllahName(
      id: 25,
      arabic: "ٱلْمُذِلُّ",
      transliteration: "Al-Mudhill",
      meaning: "The Giver of Dishonor",
      urduTranslation: "ذلیل کرنے والا",
      benefit: "دشمن کی رسوائی کے لیے پڑھیں",
    ),
    AllahName(
      id: 26,
      arabic: "ٱلسَّمِيعُ",
      transliteration: "As-Sami'",
      meaning: "The All-Hearing",
      urduTranslation: "سننے والا",
      benefit: "دعا قبول ہونے کے لیے پڑھیں",
    ),
    AllahName(
      id: 27,
      arabic: "ٱلْبَصِيرُ",
      transliteration: "Al-Basir",
      meaning: "The All-Seeing",
      urduTranslation: "دیکھنے والا",
      benefit: "نظر کی حفاظت کے لیے پڑھیں",
    ),
    AllahName(
      id: 28,
      arabic: "ٱلْحَكَمُ",
      transliteration: "Al-Hakam",
      meaning: "The Judge",
      urduTranslation: "فیصلہ کرنے والا",
      benefit: "فیصلے کی درستگی کے لیے پڑھیں",
    ),
    AllahName(
      id: 29,
      arabic: "ٱلْعَدْلُ",
      transliteration: "Al-Adl",
      meaning: "The Just",
      urduTranslation: "انصاف کرنے والا",
      benefit: "ظلم سے نجات کے لیے پڑھیں",
    ),
    AllahName(
      id: 30,
      arabic: "ٱللَّطِيفُ",
      transliteration: "Al-Latif",
      meaning: "The Subtle One",
      urduTranslation: "لطیف",
      benefit: "133 مرتبہ پڑھنے سے رزق آسان ہوتا ہے",
    ),
    AllahName(
      id: 31,
      arabic: "ٱلْخَبِيرُ",
      transliteration: "Al-Khabir",
      meaning: "The All-Aware",
      urduTranslation: "خبردار",
      benefit: "نیت کی اصلاح کے لیے پڑھیں",
    ),
    AllahName(
      id: 32,
      arabic: "ٱلْحَلِيمُ",
      transliteration: "Al-Halim",
      meaning: "The Forbearing",
      urduTranslation: "برداشت کرنے والا",
      benefit: "غصہ کنٹرول کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 33,
      arabic: "ٱلْعَظِيمُ",
      transliteration: "Al-Azim",
      meaning: "The Magnificent",
      urduTranslation: "عظیم",
      benefit: "ہر کام میں کامیابی کے لیے پڑھیں",
    ),
    AllahName(
      id: 34,
      arabic: "ٱلْغَفُورُ",
      transliteration: "Al-Ghafur",
      meaning: "The Forgiving",
      urduTranslation: "بخشش والا",
      benefit: "معافی کے لیے 1000 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 35,
      arabic: "ٱلشَّكُورُ",
      transliteration: "Ash-Shakur",
      meaning: "The Appreciative",
      urduTranslation: "شکر کرنے والا",
      benefit: "شکر ادا کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 36,
      arabic: "ٱلْعَلِيُّ",
      transliteration: "Al-Aliy",
      meaning: "The Highest",
      urduTranslation: "بلند",
      benefit: "مقاصد کی بلندی کے لیے پڑھیں",
    ),
    AllahName(
      id: 37,
      arabic: "ٱلْكَبِيرُ",
      transliteration: "Al-Kabir",
      meaning: "The Greatest",
      urduTranslation: "بزرگ",
      benefit: "عظمت حاصل کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 38,
      arabic: "ٱلْحَفِيظُ",
      transliteration: "Al-Hafiz",
      meaning: "The Preserver",
      urduTranslation: "حفاظت کرنے والا",
      benefit: "ہر خطرے سے حفاظت کے لیے پڑھیں",
    ),
    AllahName(
      id: 39,
      arabic: "ٱلْمُقِيتُ",
      transliteration: "Al-Muqit",
      meaning: "The Sustainer",
      urduTranslation: "قوت دینے والا",
      benefit: "طاقت کے لیے پڑھیں",
    ),
    AllahName(
      id: 40,
      arabic: "ٱلْحَسِيبُ",
      transliteration: "Al-Hasib",
      meaning: "The Reckoner",
      urduTranslation: "حساب لینے والا",
      benefit: "حساب آسان کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 41,
      arabic: "ٱلْجَلِيلُ",
      transliteration: "Al-Jalil",
      meaning: "The Majestic",
      urduTranslation: "جلال والا",
      benefit: "شان و شوکت کے لیے پڑھیں",
    ),
    AllahName(
      id: 42,
      arabic: "ٱلْكَرِيمُ",
      transliteration: "Al-Karim",
      meaning: "The Generous",
      urduTranslation: "کریم",
      benefit: "حاجت روائی کے لیے 269 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 43,
      arabic: "ٱلرَّقِيبُ",
      transliteration: "Ar-Raqib",
      meaning: "The Watchful",
      urduTranslation: "نگران",
      benefit: "حفاظت کے لیے پڑھیں",
    ),
    AllahName(
      id: 44,
      arabic: "ٱلْمُجِيبُ",
      transliteration: "Al-Mujib",
      meaning: "The Responsive",
      urduTranslation: "دعا قبول کرنے والا",
      benefit: "دعا کے وقت 55 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 45,
      arabic: "ٱلْوَاسِعُ",
      transliteration: "Al-Wasi'",
      meaning: "The All-Pervading",
      urduTranslation: "وسیع",
      benefit: "رزق میں کشادگی کے لیے پڑھیں",
    ),
    AllahName(
      id: 46,
      arabic: "ٱلْحَكِيمُ",
      transliteration: "Al-Hakim",
      meaning: "The Wise",
      urduTranslation: "حکمت والا",
      benefit: "حکمت کے لیے 78 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 47,
      arabic: "ٱلْوَدُودُ",
      transliteration: "Al-Wadud",
      meaning: "The Loving One",
      urduTranslation: "محبت کرنے والا",
      benefit: "محبت حاصل کرنے کے لیے 1000 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 48,
      arabic: "ٱلْمَجِيدُ",
      transliteration: "Al-Majid",
      meaning: "The Glorious",
      urduTranslation: "مجلل",
      benefit: "شان و شوکت کے لیے پڑھیں",
    ),
    AllahName(
      id: 49,
      arabic: "ٱلْبَاعِثُ",
      transliteration: "Al-Ba'ith",
      meaning: "The Resurrector",
      urduTranslation: "زندہ کرنے والا",
      benefit: "روحانی بیداری کے لیے پڑھیں",
    ),
    AllahName(
      id: 50,
      arabic: "ٱلشَّهِيدُ",
      transliteration: "Ash-Shahid",
      meaning: "The Witness",
      urduTranslation: "گواہ",
      benefit: "سچائی کے لیے پڑھیں",
    ),
    AllahName(
      id: 51,
      arabic: "ٱلْحَقُّ",
      transliteration: "Al-Haqq",
      meaning: "The Truth",
      urduTranslation: "حق",
      benefit: "حق بات کہنے کی ہمت کے لیے پڑھیں",
    ),
    AllahName(
      id: 52,
      arabic: "ٱلْوَكِيلُ",
      transliteration: "Al-Wakil",
      meaning: "The Trustee",
      urduTranslation: "کارساز",
      benefit: "66 مرتبہ پڑھنے سے مشکلات حل ہوتی ہیں",
    ),
    AllahName(
      id: 53,
      arabic: "ٱلْقَوِيُّ",
      transliteration: "Al-Qawiyy",
      meaning: "The Strong",
      urduTranslation: "طاقتور",
      benefit: "طاقت کے لیے پڑھیں",
    ),
    AllahName(
      id: 54,
      arabic: "ٱلْمَتِينُ",
      transliteration: "Al-Matin",
      meaning: "The Firm One",
      urduTranslation: "مضبوط",
      benefit: "استقامت کے لیے پڑھیں",
    ),
    AllahName(
      id: 55,
      arabic: "ٱلْوَلِيُّ",
      transliteration: "Al-Waliyy",
      meaning: "The Protecting Friend",
      urduTranslation: "دوست",
      benefit: "حفاظت کے لیے پڑھیں",
    ),
    AllahName(
      id: 56,
      arabic: "ٱلْحَمِيدُ",
      transliteration: "Al-Hamid",
      meaning: "The Praiseworthy",
      urduTranslation: "قابل تعریف",
      benefit: "ہر حالت میں حمد کے لیے پڑھیں",
    ),
    AllahName(
      id: 57,
      arabic: "ٱلْمُحْصِي",
      transliteration: "Al-Muhsi",
      meaning: "The Counter",
      urduTranslation: "گننے والا",
      benefit: "احتیاط کے لیے پڑھیں",
    ),
    AllahName(
      id: 58,
      arabic: "ٱلْمُبْدِئُ",
      transliteration: "Al-Mubdi'",
      meaning: "The Originator",
      urduTranslation: "شروع کرنے والا",
      benefit: "نئے کام کے لیے پڑھیں",
    ),
    AllahName(
      id: 59,
      arabic: "ٱلْمُعِيدُ",
      transliteration: "Al-Mu'id",
      meaning: "The Restorer",
      urduTranslation: "لوٹانے والا",
      benefit: "کھوئی ہوئی چیز کے لیے پڑھیں",
    ),
    AllahName(
      id: 60,
      arabic: "ٱلْمُحْيِي",
      transliteration: "Al-Muhyi",
      meaning: "The Giver of Life",
      urduTranslation: "زندہ کرنے والا",
      benefit: "صحت کے لیے 68 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 61,
      arabic: "ٱلْمُمِيتُ",
      transliteration: "Al-Mumit",
      meaning: "The Creator of Death",
      urduTranslation: "موت دینے والا",
      benefit: "دشمن کی تباہی کے لیے پڑھیں",
    ),
    AllahName(
      id: 62,
      arabic: "ٱلْحَيُّ",
      transliteration: "Al-Hayy",
      meaning: "The Ever-Living",
      urduTranslation: "ہمیشہ زندہ",
      benefit: "طویل عمر کے لیے پڑھیں",
    ),
    AllahName(
      id: 63,
      arabic: "ٱلْقَيُّومُ",
      transliteration: "Al-Qayyum",
      meaning: "The Self-Subsisting",
      urduTranslation: "قائم رکھنے والا",
      benefit: "ہر پڑھنے سے 1000 نیکیاں ملتی ہیں",
    ),
    AllahName(
      id: 64,
      arabic: "ٱلْوَاجِدُ",
      transliteration: "Al-Wajid",
      meaning: "The Finder",
      urduTranslation: "پانے والا",
      benefit: "کھوئی چیز ملنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 65,
      arabic: "ٱلْمَاجِدُ",
      transliteration: "Al-Majid",
      meaning: "The Noble",
      urduTranslation: "شان والا",
      benefit: "عزت کے لیے پڑھیں",
    ),
    AllahName(
      id: 66,
      arabic: "ٱلْوَاحِدُ",
      transliteration: "Al-Wahid",
      meaning: "The Unique One",
      urduTranslation: "ایک",
      benefit: "خلوص کے لیے پڑھیں",
    ),
    AllahName(
      id: 67,
      arabic: "ٱلْأَحَدُ",
      transliteration: "Al-Ahad",
      meaning: "The One",
      urduTranslation: "واحد",
      benefit: "توحید کے لیے 1000 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 68,
      arabic: "ٱلصَّمَدُ",
      transliteration: "As-Samad",
      meaning: "The Eternal",
      urduTranslation: "بے نیاز",
      benefit: "حاجت روائی کے لیے 134 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 69,
      arabic: "ٱلْقَادِرُ",
      transliteration: "Al-Qadir",
      meaning: "The Able",
      urduTranslation: "قدرت والا",
      benefit: "مشکل کام کے لیے پڑھیں",
    ),
    AllahName(
      id: 70,
      arabic: "ٱلْمُقْتَدِرُ",
      transliteration: "Al-Muqtadir",
      meaning: "The Powerful",
      urduTranslation: "اختیار والا",
      benefit: "اختیار حاصل کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 71,
      arabic: "ٱلْمُقَدِّمُ",
      transliteration: "Al-Muqaddim",
      meaning: "The Expediter",
      urduTranslation: "آگے کرنے والا",
      benefit: "ترقی کے لیے پڑھیں",
    ),
    AllahName(
      id: 72,
      arabic: "ٱلْمُؤَخِّرُ",
      transliteration: "Al-Mu'akhkhir",
      meaning: "The Delayer",
      urduTranslation: "پیچھے کرنے والا",
      benefit: "برے وقت کو ٹالنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 73,
      arabic: "ٱلْأَوَّلُ",
      transliteration: "Al-Awwal",
      meaning: "The First",
      urduTranslation: "پہلا",
      benefit: "ہر کام شروع کرنے سے پہلے پڑھیں",
    ),
    AllahName(
      id: 74,
      arabic: "ٱلْآخِرُ",
      transliteration: "Al-Akhir",
      meaning: "The Last",
      urduTranslation: "آخر",
      benefit: "ہر کام ختم کرنے کے بعد پڑھیں",
    ),
    AllahName(
      id: 75,
      arabic: "ٱلظَّاهِرُ",
      transliteration: "Az-Zahir",
      meaning: "The Manifest",
      urduTranslation: "ظاہر",
      benefit: "کامیابی ظاہر ہونے کے لیے پڑھیں",
    ),
    AllahName(
      id: 76,
      arabic: "ٱلْبَاطِنُ",
      transliteration: "Al-Batin",
      meaning: "The Hidden",
      urduTranslation: "پوشیدہ",
      benefit: "پوشیدہ علم کے لیے پڑھیں",
    ),
    AllahName(
      id: 77,
      arabic: "ٱلْوَالِي",
      transliteration: "Al-Wali",
      meaning: "The Governor",
      urduTranslation: "حاکم",
      benefit: "حکومت کے لیے پڑھیں",
    ),
    AllahName(
      id: 78,
      arabic: "ٱلْمُتَعَالِي",
      transliteration: "Al-Muta'ali",
      meaning: "The Most Exalted",
      urduTranslation: "بلند تر",
      benefit: "بلندی حاصل کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 79,
      arabic: "ٱلْبَرُّ",
      transliteration: "Al-Barr",
      meaning: "The Source of All Goodness",
      urduTranslation: "نیک",
      benefit: "نیکیوں میں اضافے کے لیے پڑھیں",
    ),
    AllahName(
      id: 80,
      arabic: "ٱلتَّوَّابُ",
      transliteration: "At-Tawwab",
      meaning: "The Accepter of Repentance",
      urduTranslation: "توبہ قبول کرنے والا",
      benefit: "توبہ کے وقت 360 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 81,
      arabic: "ٱلْمُنْتَقِمُ",
      transliteration: "Al-Muntaqim",
      meaning: "The Avenger",
      urduTranslation: "بدلہ لینے والا",
      benefit: "ظالم سے بدلہ لینے کے لیے پڑھیں",
    ),
    AllahName(
      id: 82,
      arabic: "ٱلْعَفُوُّ",
      transliteration: "Al-Afuww",
      meaning: "The Pardoner",
      urduTranslation: "معاف کرنے والا",
      benefit: "معافی کے لیے 166 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 83,
      arabic: "ٱلرَّؤُوفُ",
      transliteration: "Ar-Ra'uf",
      meaning: "The Compassionate",
      urduTranslation: "نرمی کرنے والا",
      benefit: "رحمت کے لیے 286 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 84,
      arabic: "مَالِكُ ٱلْمُلْكِ",
      transliteration: "Malik-ul-Mulk",
      meaning: "The Owner of All Sovereignty",
      urduTranslation: "بادشاہت کا مالک",
      benefit: "حکومت کے لیے 212 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 85,
      arabic: "ذُو ٱلْجَلَالِ وَٱلْإِكْرَامِ",
      transliteration: "Dhul-Jalali wal-Ikram",
      meaning: "Lord of Majesty and Generosity",
      urduTranslation: "جلال اور کریم والا",
      benefit: "عزت کے لیے 1100 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 86,
      arabic: "ٱلْمُقْسِطُ",
      transliteration: "Al-Muqsit",
      meaning: "The Equitable",
      urduTranslation: "انصاف کرنے والا",
      benefit: "انصاف کے لیے پڑھیں",
    ),
    AllahName(
      id: 87,
      arabic: "ٱلْجَامِعُ",
      transliteration: "Al-Jami'",
      meaning: "The Gatherer",
      urduTranslation: "جمع کرنے والا",
      benefit: "جمع ہونے کے لیے پڑھیں",
    ),
    AllahName(
      id: 88,
      arabic: "ٱلْغَنِيُّ",
      transliteration: "Al-Ghaniyy",
      meaning: "The Self-Sufficient",
      urduTranslation: "بے نیاز",
      benefit: "غنی ہونے کے لیے 1060 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 89,
      arabic: "ٱلْمُغْنِي",
      transliteration: "Al-Mughni",
      meaning: "The Enricher",
      urduTranslation: "غنی کرنے والا",
      benefit: "غنی ہونے کے لیے پڑھیں",
    ),
    AllahName(
      id: 90,
      arabic: "ٱلْمَانِعُ",
      transliteration: "Al-Mani'",
      meaning: "The Preventer",
      urduTranslation: "روکنے والا",
      benefit: "برائیوں سے بچنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 91,
      arabic: "ٱلضَّارُّ",
      transliteration: "Ad-Darr",
      meaning: "The Distresser",
      urduTranslation: "تکلیف دینے والا",
      benefit: "دشمن کی تباہی کے لیے پڑھیں",
    ),
    AllahName(
      id: 92,
      arabic: "ٱلنَّافِعُ",
      transliteration: "An-Nafi'",
      meaning: "The Propitious",
      urduTranslation: "نفع دینے والا",
      benefit: "نفع کے لیے 51 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 93,
      arabic: "ٱلنُّورُ",
      transliteration: "An-Nur",
      meaning: "The Light",
      urduTranslation: "نور",
      benefit: "نورانیت کے لیے 256 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 94,
      arabic: "ٱلْهَادِي",
      transliteration: "Al-Hadi",
      meaning: "The Guide",
      urduTranslation: "ہدایت دینے والا",
      benefit: "ہدایت کے لیے 20 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 95,
      arabic: "ٱلْبَدِيعُ",
      transliteration: "Al-Badi'",
      meaning: "The Incomparable",
      urduTranslation: "بے مثال",
      benefit: "نئی چیزیں تخلیق کرنے کے لیے پڑھیں",
    ),
    AllahName(
      id: 96,
      arabic: "ٱلْبَاقِي",
      transliteration: "Al-Baqi",
      meaning: "The Everlasting",
      urduTranslation: "ہمیشہ رہنے والا",
      benefit: "دائمی چیزوں کے لیے پڑھیں",
    ),
    AllahName(
      id: 97,
      arabic: "ٱلْوَارِثُ",
      transliteration: "Al-Warith",
      meaning: "The Ultimate Inheritor",
      urduTranslation: "وراثت دینے والا",
      benefit: "وراثت کے لیے 707 مرتبہ پڑھیں",
    ),
    AllahName(
      id: 98,
      arabic: "ٱلرَّشِيدُ",
      transliteration: "Ar-Rashid",
      meaning: "The Guide to the Right Path",
      urduTranslation: "ہدایت والا",
      benefit: "رہنمائی کے لیے پڑھیں",
    ),
    AllahName(
      id: 99,
      arabic: "ٱلصَّبُورُ",
      transliteration: "As-Sabur",
      meaning: "The Patient One",
      urduTranslation: "صبر کرنے والا",
      benefit: "صبر کے لیے 298 مرتبہ پڑھیں",
    ),
  ];

  final List<ProphetName> prophetNames = [
    ProphetName(
      id: 1,
      arabic: "مُحَمَّد",
      transliteration: "Muhammad",
      meaning: "The Praised One",
      urduTranslation: "تعریف کیا ہوا",
      details: "آخری نبی، اللہ کے رسول، رحمت للعالمین",
    ),
    ProphetName(
      id: 2,
      arabic: "أَحْمَد",
      transliteration: "Ahmad",
      meaning: "Most Praiseworthy",
      urduTranslation: "سب سے زیادہ قابل تعریف",
      details: "قرآن میں ذکر، آسمانی کتاب میں بشارت",
    ),
    ProphetName(
      id: 3,
      arabic: "حَامِد",
      transliteration: "Hamid",
      meaning: "Praiser",
      urduTranslation: "تعریف کرنے والا",
      details: "اللہ کی حمد بیان کرنے والے",
    ),
    ProphetName(
      id: 4,
      arabic: "مَاحٍ",
      transliteration: "Mahi",
      meaning: "Eraser",
      urduTranslation: "مٹانے والا",
      details: "کفر کو مٹانے والے",
    ),
    ProphetName(
      id: 5,
      arabic: "حَاشِر",
      transliteration: "Hashir",
      meaning: "Gatherer",
      urduTranslation: "جمع کرنے والا",
      details: "قیامت کے دن لوگوں کو جمع کرنے والے",
    ),
    ProphetName(
      id: 6,
      arabic: "عَاقِب",
      transliteration: "Aqib",
      meaning: "Last",
      urduTranslation: "آخر",
      details: "آخری نبی، کوئی نبی ان کے بعد نہیں",
    ),
    ProphetName(
      id: 7,
      arabic: "مُقَفِّي",
      transliteration: "Muqaffi",
      meaning: "Follower",
      urduTranslation: "پیروی کرنے والا",
      details: "پچھلے انبیاء کی پیروی کرنے والے",
    ),
    ProphetName(
      id: 8,
      arabic: "نَبِيُّ التَّوْبَةِ",
      transliteration: "Nabi al-Tawbah",
      meaning: "Prophet of Repentance",
      urduTranslation: "توبہ کا نبی",
      details: "توبہ کی طرف بلانے والے",
    ),
    ProphetName(
      id: 9,
      arabic: "نَبِيُّ الرَّحْمَةِ",
      transliteration: "Nabi al-Rahmah",
      meaning: "Prophet of Mercy",
      urduTranslation: "رحمت کا نبی",
      details: "ساری کائنات کے لیے رحمت",
    ),
    ProphetName(
      id: 10,
      arabic: "نَبِيُّ الْمَلْحَمَةِ",
      transliteration: "Nabi al-Malhamah",
      meaning: "Prophet of War",
      urduTranslation: "جنگ کا نبی",
      details: "حق کے لیے جہاد کرنے والے",
    ),
    ProphetName(
      id: 11,
      arabic: "الفَاتِح",
      transliteration: "Al-Fatih",
      meaning: "The Opener",
      urduTranslation: "کھولنے والا",
      details: "دل اور فتوحات کھولنے والے",
    ),
    ProphetName(
      id: 12,
      arabic: "الْأُمِّي",
      transliteration: "Al-Ummi",
      meaning: "The Unlettered",
      urduTranslation: "امّی",
      details: "پڑھے لکھے نہ ہونے کے باوجود علم والے",
    ),
    ProphetName(
      id: 13,
      arabic: "طَاهِر",
      transliteration: "Tahir",
      meaning: "Pure",
      urduTranslation: "پاک",
      details: "ہر قسم کے گناہوں سے پاک",
    ),
    ProphetName(
      id: 14,
      arabic: "مُطَهَّر",
      transliteration: "Mutahhar",
      meaning: "Purified",
      urduTranslation: "پاک کیا گیا",
      details: "اللہ کی طرف سے پاک کیے گئے",
    ),
    ProphetName(
      id: 15,
      arabic: "قَاسِم",
      transliteration: "Qasim",
      meaning: "Distributor",
      urduTranslation: "تقسیم کرنے والا",
      details: "جنت اور دوزخ تقسیم کرنے والے",
    ),
    ProphetName(
      id: 16,
      arabic: "شَاهِد",
      transliteration: "Shahid",
      meaning: "Witness",
      urduTranslation: "گواہ",
      details: "اپنی امت کے حق میں گواہ",
    ),
    ProphetName(
      id: 17,
      arabic: "شَاكِر",
      transliteration: "Shakir",
      meaning: "Thankful",
      urduTranslation: "شکر گزار",
      details: "اللہ کا شکر ادا کرنے والے",
    ),
    ProphetName(
      id: 18,
      arabic: "شَكُور",
      transliteration: "Shakur",
      meaning: "Most Grateful",
      urduTranslation: "نہایت شکر گزار",
      details: "سب سے زیادہ شکر گزار",
    ),
    ProphetName(
      id: 19,
      arabic: "مُشَفَّع",
      transliteration: "Mushaffa",
      meaning: "Intercessor",
      urduTranslation: "شفاعت کرنے والا",
      details: "قیامت کے دن شفاعت کرنے والے",
    ),
    ProphetName(
      id: 20,
      arabic: "مُشَفَّعٌ فِيهِ",
      transliteration: "Mushaffa' fih",
      meaning: "One whose intercession is accepted",
      urduTranslation: "جس کی شفاعت قبول ہو",
      details: "جس کی شفاعت اللہ قبول کرے گا",
    ),
    ProphetName(
      id: 21,
      arabic: "صَاحِبُ الْحَوْض",
      transliteration: "Sahib al-Hawd",
      meaning: "Owner of the Pond",
      urduTranslation: "حوض کے مالک",
      details: "قیامت کے دن حوض کوثر کے مالک",
    ),
    ProphetName(
      id: 22,
      arabic: "صَاحِبُ التَّاجِ",
      transliteration: "Sahib al-Taj",
      meaning: "Owner of the Crown",
      urduTranslation: "تاج کے مالک",
      details: "قیامت کے دن تاج پہننے والے",
    ),
    ProphetName(
      id: 23,
      arabic: "صَاحِبُ الْمِيرَاثِ",
      transliteration: "Sahib al-Mirath",
      meaning: "Owner of Inheritance",
      urduTranslation: "وراثت کے مالک",
      details: "انبیاء کی وراثت کے وارث",
    ),
    ProphetName(
      id: 24,
      arabic: "صَاحِبُ اللِّوَاء",
      transliteration: "Sahib al-Liwa",
      meaning: "Owner of the Flag",
      urduTranslation: "پرچم کے مالک",
      details: "قیامت کے دن پرچم حمد اٹھانے والے",
    ),
    ProphetName(
      id: 25,
      arabic: "صَاحِبُ الْمَقَامِ الْمَحْمُود",
      transliteration: "Sahib al-Maqam al-Mahmud",
      meaning: "Owner of Praised Station",
      urduTranslation: "مقام محمود کے مالک",
      details: "قیامت کے دن مقام محمود پر فائز ہوں گے",
    ),
    ProphetName(
      id: 26,
      arabic: "إِمَامُ الْمُتَّقِينَ",
      transliteration: "Imam al-Muttaqin",
      meaning: "Leader of the Pious",
      urduTranslation: "متقین کے امام",
      details: "پرہیزگاروں کے امام",
    ),
    ProphetName(
      id: 27,
      arabic: "إِمَامُ الْمُرْسَلِينَ",
      transliteration: "Imam al-Mursalin",
      meaning: "Leader of the Messengers",
      urduTranslation: "مرسلین کے امام",
      details: "تمام رسولوں کے امام",
    ),
    ProphetName(
      id: 28,
      arabic: "قُرَّةُ الْعَيْنِ",
      transliteration: "Qurrat al-Ayn",
      meaning: "Coolness of the Eyes",
      urduTranslation: "آنکھوں کی ٹھنڈک",
      details: "اللہ اور مومنین کی آنکھوں کی ٹھنڈک",
    ),
    ProphetName(
      id: 29,
      arabic: "مُنْذِر",
      transliteration: "Mundhir",
      meaning: "Warner",
      urduTranslation: "ڈرانے والا",
      details: "عذاب سے ڈرانے والے",
    ),
    ProphetName(
      id: 30,
      arabic: "نَذِير",
      transliteration: "Nadhir",
      meaning: "Warner",
      urduTranslation: "خبردار کرنے والا",
      details: "کافروں کو عذاب سے خبردار کرنے والے",
    ),
    ProphetName(
      id: 31,
      arabic: "بَشِير",
      transliteration: "Bashir",
      meaning: "Bearer of Good News",
      urduTranslation: "خوشخبری دینے والا",
      details: "مومنین کو جنت کی خوشخبری دینے والے",
    ),
    ProphetName(
      id: 32,
      arabic: "دَاعِي",
      transliteration: "Da'i",
      meaning: "Caller",
      urduTranslation: "بلانے والا",
      details: "اللہ کی طرف بلانے والے",
    ),
    ProphetName(
      id: 33,
      arabic: "هَادٍ",
      transliteration: "Hadi",
      meaning: "Guide",
      urduTranslation: "ہدایت کرنے والا",
      details: "سیدھے راستے کی ہدایت کرنے والے",
    ),
    ProphetName(
      id: 34,
      arabic: "مُهَيْمِن",
      transliteration: "Muhaymin",
      meaning: "Guardian",
      urduTranslation: "محافظ",
      details: "کتابوں کا محافظ",
    ),
    ProphetName(
      id: 35,
      arabic: "نُور",
      transliteration: "Nur",
      meaning: "Light",
      urduTranslation: "نور",
      details: "دنیا کے لیے نور",
    ),
    ProphetName(
      id: 36,
      arabic: "مِصْبَاح",
      transliteration: "Misbah",
      meaning: "Lamp",
      urduTranslation: "چراغ",
      details: "ہدایت کا چراغ",
    ),
    ProphetName(
      id: 37,
      arabic: "سِرَاج",
      transliteration: "Siraj",
      meaning: "Lamp",
      urduTranslation: "چراغ",
      details: "روشن چراغ",
    ),
    ProphetName(
      id: 38,
      arabic: "سِرَاجٌ مُنِير",
      transliteration: "Siraj Munir",
      meaning: "Illuminating Lamp",
      urduTranslation: "روشن کرنے والا چراغ",
      details: "دنیا کو روشن کرنے والا چراغ",
    ),
    ProphetName(
      id: 39,
      arabic: "نَجْم",
      transliteration: "Najm",
      meaning: "Star",
      urduTranslation: "ستارہ",
      details: "ہدایت کا ستارہ",
    ),
    ProphetName(
      id: 40,
      arabic: "هُدًى",
      transliteration: "Huda",
      meaning: "Guidance",
      urduTranslation: "ہدایت",
      details: "ہدایت کا سرچشمہ",
    ),
    ProphetName(
      id: 41,
      arabic: "رَحْمَةٌ لِّلْعَالَمِينَ",
      transliteration: "Rahmatun lil-Alamin",
      meaning: "Mercy for the worlds",
      urduTranslation: "جہانوں کے لیے رحمت",
      details: "تمام جہانوں کے لیے رحمت",
    ),
    ProphetName(
      id: 42,
      arabic: "مُبِين",
      transliteration: "Mubin",
      meaning: "Clear",
      urduTranslation: "واضح",
      details: "حق کو واضح کرنے والے",
    ),
    ProphetName(
      id: 43,
      arabic: "بَيَان",
      transliteration: "Bayan",
      meaning: "Eloquent",
      urduTranslation: "فصیح",
      details: "فصیح و بلیغ زبان والے",
    ),
    ProphetName(
      id: 44,
      arabic: "صَادِق",
      transliteration: "Sadiq",
      meaning: "Truthful",
      urduTranslation: "سچا",
      details: "ہمیشہ سچ بولنے والے",
    ),
    ProphetName(
      id: 45,
      arabic: "مَصْدُوق",
      transliteration: "Masduq",
      meaning: "Confirmed as Truthful",
      urduTranslation: "سچا قرار دیا گیا",
      details: "اللہ کی طرف سے سچا قرار دیے گئے",
    ),
    ProphetName(
      id: 46,
      arabic: "أَمِين",
      transliteration: "Amin",
      meaning: "Trustworthy",
      urduTranslation: "امین",
      details: "سب سے زیادہ امانت دار",
    ),
    ProphetName(
      id: 47,
      arabic: "حَبِيبُ اللهِ",
      transliteration: "Habib Allah",
      meaning: "Beloved of Allah",
      urduTranslation: "اللہ کے محبوب",
      details: "اللہ کے سب سے محبوب",
    ),
    ProphetName(
      id: 48,
      arabic: "خَلِيلُ اللهِ",
      transliteration: "Khalil Allah",
      meaning: "Friend of Allah",
      urduTranslation: "اللہ کے دوست",
      details: "اللہ کے خاص دوست",
    ),
    ProphetName(
      id: 49,
      arabic: "نَجِيّ اللهِ",
      transliteration: "Naji Allah",
      meaning: "Confidant of Allah",
      urduTranslation: "اللہ کے رازدار",
      details: "اللہ کے رازوں کے امین",
    ),
    ProphetName(
      id: 50,
      arabic: "كَلِيمُ اللهِ",
      transliteration: "Kalim Allah",
      meaning: "One who spoke with Allah",
      urduTranslation: "اللہ سے بات کرنے والا",
      details: "اللہ سے براہ راست بات کرنے والے",
    ),
    ProphetName(
      id: 51,
      arabic: "رَسُولُ اللهِ",
      transliteration: "Rasul Allah",
      meaning: "Messenger of Allah",
      urduTranslation: "اللہ کے رسول",
      details: "اللہ کے بھیجے ہوئے رسول",
    ),
    ProphetName(
      id: 52,
      arabic: "عَبْدُ اللهِ",
      transliteration: "Abd Allah",
      meaning: "Servant of Allah",
      urduTranslation: "اللہ کا بندہ",
      details: "اللہ کا محبوب بندہ",
    ),
    ProphetName(
      id: 53,
      arabic: "خَاتَمُ النَّبِيِّينَ",
      transliteration: "Khatam al-Nabiyyin",
      meaning: "Seal of the Prophets",
      urduTranslation: "انبیاء کی مہر",
      details: "آخری نبی، انبیاء کی سلسلے کی تکمیل",
    ),
    ProphetName(
      id: 54,
      arabic: "سَيِّدُ وَلَدِ آدَمَ",
      transliteration: "Sayyid Walad Adam",
      meaning: "Leader of the Children of Adam",
      urduTranslation: "اولاد آدم کے سردار",
      details: "تمام انسانوں کے سردار",
    ),
    ProphetName(
      id: 55,
      arabic: "إِمَامُ الْأَنبِيَاءِ",
      transliteration: "Imam al-Anbiya",
      meaning: "Leader of the Prophets",
      urduTranslation: "انبیاء کے امام",
      details: "تمام انبیاء کے امام",
    ),
    ProphetName(
      id: 56,
      arabic: "قَائِدُ الْغُرِّ الْمُحَجَّلِينَ",
      transliteration: "Qaid al-Ghurr al-Muhajjalin",
      meaning: "Leader of the Bright-Faced",
      urduTranslation: "چمکتی پیشانیوں والوں کے قائد",
      details: "قیامت کے دن چمکتی پیشانیوں والوں کے قائد",
    ),
    ProphetName(
      id: 57,
      arabic: "صَاحِبُ الشَّفَاعَةِ",
      transliteration: "Sahib al-Shafa'ah",
      meaning: "Owner of Intercession",
      urduTranslation: "شفاعت کے مالک",
      details: "قیامت کے دن شفاعت کرنے والے",
    ),
    ProphetName(
      id: 58,
      arabic: "مُجَابُ الدَّعْوَةِ",
      transliteration: "Mujab al-Da'wah",
      meaning: "One whose supplication is answered",
      urduTranslation: "جس کی دعا قبول ہو",
      details: "جس کی دعا اللہ قبول فرماتا ہے",
    ),
    ProphetName(
      id: 59,
      arabic: "صَاحِبُ الْوَسِيلَةِ",
      transliteration: "Sahib al-Wasilah",
      meaning: "Owner of the Highest Station",
      urduTranslation: "وسیلے کے مالک",
      details: "اللہ کے نزدیک بلند ترین مقام والے",
    ),
    ProphetName(
      id: 60,
      arabic: "صَاحِبُ الْفَضِيلَةِ",
      transliteration: "Sahib al-Fadilah",
      meaning: "Owner of Excellence",
      urduTranslation: "فضیلت کے مالک",
      details: "سب سے زیادہ فضیلت والے",
    ),
    ProphetName(
      id: 61,
      arabic: "سَيِّدُ الْكَوْنَيْنِ",
      transliteration: "Sayyid al-Kawnayn",
      meaning: "Master of the Two Worlds",
      urduTranslation: "دونوں جہانوں کے سردار",
      details: "دنیا و آخرت دونوں کے سردار",
    ),
    ProphetName(
      id: 62,
      arabic: "رَحْمَةٌ مُلْقَاةٌ",
      transliteration: "Rahmatun Mulqat",
      meaning: "Sent Mercy",
      urduTranslation: "بھیجی ہوئی رحمت",
      details: "اللہ کی طرف سے بھیجی ہوئی رحمت",
    ),
    ProphetName(
      id: 63,
      arabic: "نِعْمَةُ اللهِ",
      transliteration: "Ni'mat Allah",
      meaning: "Blessing of Allah",
      urduTranslation: "اللہ کی نعمت",
      details: "اللہ کی سب سے بڑی نعمت",
    ),
    ProphetName(
      id: 64,
      arabic: "هُدَايَةُ اللهِ",
      transliteration: "Hidayat Allah",
      meaning: "Guidance of Allah",
      urduTranslation: "اللہ کی ہدایت",
      details: "اللہ کی طرف سے ہدایت",
    ),
    ProphetName(
      id: 65,
      arabic: "نَبِيُّ الْأُمِّيِّينَ",
      transliteration: "Nabi al-Ummiyyin",
      meaning: "Prophet of the Unlettered",
      urduTranslation: "امّیوں کے نبی",
      details: "پڑھے لکھے نہ ہونے والوں کے نبی",
    ),
    ProphetName(
      id: 66,
      arabic: "رَءُوفٌ رَحِيمٌ",
      transliteration: "Ra'uf Rahim",
      meaning: "Kind and Merciful",
      urduTranslation: "نرمی اور رحم والا",
      details: "امت کے لیے نہایت نرمی اور رحم کرنے والے",
    ),
    ProphetName(
      id: 67,
      arabic: "مُطَاع",
      transliteration: "Muta",
      meaning: "Obeyed",
      urduTranslation: "اطاعت کیا گیا",
      details: "جس کی اطاعت فرض ہے",
    ),
    ProphetName(
      id: 68,
      arabic: "أَوْلَى بِالْمُؤْمِنِينَ مِنْ أَنفُسِهِمْ",
      transliteration: "Awwla bil-Mu'minin min anfusihim",
      meaning: "Closer to the believers than themselves",
      urduTranslation: "مومنوں سے ان کی جانوں سے زیادہ قریب",
      details: "مومنوں کی بہتری چاہنے والے",
    ),
    ProphetName(
      id: 69,
      arabic: "شَافِع",
      transliteration: "Shafi",
      meaning: "Healer",
      urduTranslation: "شفا دینے والا",
      details: "بیماریوں سے شفا دینے والے",
    ),
    ProphetName(
      id: 70,
      arabic: "مُشَفِّع",
      transliteration: "Mushaffi",
      meaning: "One who intercedes",
      urduTranslation: "شفاعت کرانے والا",
      details: "اپنی امت کی شفاعت کرانے والے",
    ),
    ProphetName(
      id: 71,
      arabic: "خَاتِم",
      transliteration: "Khatim",
      meaning: "Seal",
      urduTranslation: "مہر",
      details: "نبوت کی مہر",
    ),
    ProphetName(
      id: 72,
      arabic: "مَخْصُوص",
      transliteration: "Makhsus",
      meaning: "Specified",
      urduTranslation: "مخصوص",
      details: "اللہ کی طرف سے خصوصی انتخاب",
    ),
    ProphetName(
      id: 73,
      arabic: "مُرْسَل",
      transliteration: "Mursal",
      meaning: "Sent",
      urduTranslation: "بھیجا گیا",
      details: "اللہ کی طرف سے بھیجے گئے",
    ),
    ProphetName(
      id: 74,
      arabic: "مَبْعُوث",
      transliteration: "Mab'uth",
      meaning: "Sent as Messenger",
      urduTranslation: "بطور رسول بھیجا گیا",
      details: "رسول بنا کر بھیجے گئے",
    ),
    ProphetName(
      id: 75,
      arabic: "مُنَزَّلٌ عَلَيْهِ",
      transliteration: "Munazzal alayh",
      meaning: "One upon whom revelation is sent",
      urduTranslation: "جس پر وحی نازل ہوئی",
      details: "قران کی وحی کے وصول کنندہ",
    ),
    ProphetName(
      id: 76,
      arabic: "مُبَلِّغ",
      transliteration: "Muballigh",
      meaning: "Conveyor",
      urduTranslation: "پہنچانے والا",
      details: "اللہ کا پیغام پہنچانے والے",
    ),
    ProphetName(
      id: 77,
      arabic: "بَشِيرٌ نَذِيرٌ",
      transliteration: "Bashir Nadhir",
      meaning: "Bearer of glad tidings and warner",
      urduTranslation: "خوشخبری دینے والا اور ڈرانے والا",
      details: "مومنین کو خوشخبری اور کافروں کو ڈرانے والے",
    ),
    ProphetName(
      id: 78,
      arabic: "دَاعِيَةٌ إِلَى اللهِ",
      transliteration: "Da'iyah ila Allah",
      meaning: "Caller to Allah",
      urduTranslation: "اللہ کی طرف بلانے والا",
      details: "اللہ کی طرف دعوت دینے والے",
    ),
    ProphetName(
      id: 79,
      arabic: "سِرَاجٌ وَهَّاجٌ",
      transliteration: "Siraj Wahhaj",
      meaning: "Brightly shining lamp",
      urduTranslation: "روشن چمکنے والا چراغ",
      details: "دنیا کو روشن کرنے والا چراغ",
    ),
    ProphetName(
      id: 80,
      arabic: "مُصْطَفَى",
      transliteration: "Mustafa",
      meaning: "Chosen",
      urduTranslation: "چنا ہوا",
      details: "اللہ کی طرف سے منتخب کردہ",
    ),
    ProphetName(
      id: 81,
      arabic: "مُجْتَبَى",
      transliteration: "Mujtaba",
      meaning: "Selected",
      urduTranslation: "منتخب کیا گیا",
      details: "خاص طور پر منتخب کیے گئے",
    ),
    ProphetName(
      id: 82,
      arabic: "مُرْتَضَى",
      transliteration: "Murtada",
      meaning: "Pleasing",
      urduTranslation: "پسندیدہ",
      details: "اللہ کے نزدیک پسندیدہ",
    ),
    ProphetName(
      id: 83,
      arabic: "صَفِيُّ اللهِ",
      transliteration: "Safi Allah",
      meaning: "Chosen Friend of Allah",
      urduTranslation: "اللہ کے چنیدہ دوست",
      details: "اللہ کے خاص دوستوں میں سے",
    ),
    ProphetName(
      id: 84,
      arabic: "نَجِيُّ اللهِ",
      transliteration: "Naji Allah",
      meaning: "Confidant of Allah",
      urduTranslation: "اللہ کے رازدار",
      details: "اللہ کے رازوں کے امین",
    ),
    ProphetName(
      id: 85,
      arabic: "خَلِيلُ الرَّحْمَن",
      transliteration: "Khalil al-Rahman",
      meaning: "Friend of the Most Merciful",
      urduTranslation: "رحمان کے دوست",
      details: "رحمان کے خصوصی دوست",
    ),
    ProphetName(
      id: 86,
      arabic: "رَسُولُ الرَّحْمَةِ",
      transliteration: "Rasul al-Rahmah",
      meaning: "Messenger of Mercy",
      urduTranslation: "رحمت کے رسول",
      details: "رحمت بنا کر بھیجے گئے",
    ),
    ProphetName(
      id: 87,
      arabic: "رَسُولُ الْمَلاحِمِ",
      transliteration: "Rasul al-Malahim",
      meaning: "Messenger of Great Battles",
      urduTranslation: "بڑی جنگوں کے رسول",
      details: "بڑی جنگوں کی ہدایت کرنے والے",
    ),
    ProphetName(
      id: 88,
      arabic: "قَائِدُ الأُمَّةِ",
      transliteration: "Qaid al-Ummah",
      meaning: "Leader of the Nation",
      urduTranslation: "امت کے قائد",
      details: "مسلم امہ کے قائد",
    ),
    ProphetName(
      id: 89,
      arabic: "إِمَامُ الْمُسْلِمِينَ",
      transliteration: "Imam al-Muslimin",
      meaning: "Leader of the Muslims",
      urduTranslation: "مسلمانوں کے امام",
      details: "تمام مسلمانوں کے امام",
    ),
    ProphetName(
      id: 90,
      arabic: "هُدَاةُ الْهُدَاةِ",
      transliteration: "Hidayat al-Huda",
      meaning: "Guide of Guides",
      urduTranslation: "ہادیوں کے ہادی",
      details: "سب ہادیوں کے رہنما",
    ),
    ProphetName(
      id: 91,
      arabic: "نُورُ الْهُدَى",
      transliteration: "Nur al-Huda",
      meaning: "Light of Guidance",
      urduTranslation: "ہدایت کا نور",
      details: "ہدایت کا روشن نور",
    ),
    ProphetName(
      id: 92,
      arabic: "بُرْهَانُ اللهِ",
      transliteration: "Burhan Allah",
      meaning: "Proof of Allah",
      urduTranslation: "اللہ کی دلیل",
      details: "اللہ کی طرف سے دلیل",
    ),
    ProphetName(
      id: 93,
      arabic: "بَشِيرُ الْمُتَّقِينَ",
      transliteration: "Bashir al-Muttaqin",
      meaning: "Bearer of glad tidings for the pious",
      urduTranslation: "متقین کو خوشخبری دینے والا",
      details: "پرہیزگاروں کو جنت کی خوشخبری دینے والے",
    ),
    ProphetName(
      id: 94,
      arabic: "نَذِيرُ الْمُجْرِمِينَ",
      transliteration: "Nadhir al-Mujrimin",
      meaning: "Warner of the criminals",
      urduTranslation: "مجرمین کو ڈرانے والا",
      details: "گناہگاروں کو عذاب سے ڈرانے والے",
    ),
    ProphetName(
      id: 95,
      arabic: "دَاعِي الْخَيْرِ",
      transliteration: "Da'i al-Khayr",
      meaning: "Caller to good",
      urduTranslation: "بھلائی کی طرف بلانے والا",
      details: "ہر بھلائی کی طرف دعوت دینے والے",
    ),
    ProphetName(
      id: 96,
      arabic: "هَادِي الْأُمَّةِ",
      transliteration: "Hadi al-Ummah",
      meaning: "Guide of the Nation",
      urduTranslation: "امت کے ہادی",
      details: "پوری امت کے رہنما",
    ),
    ProphetName(
      id: 97,
      arabic: "رَحْمَةُ الْمَوْجُودَاتِ",
      transliteration: "Rahmat al-Mawjudat",
      meaning: "Mercy of all creations",
      urduTranslation: "تمام مخلوقات کے لیے رحمت",
      details: "ہر مخلوق کے لیے رحمت",
    ),
    ProphetName(
      id: 98,
      arabic: "سِرَاجُ الْعَالَمِينَ",
      transliteration: "Siraj al-Alamin",
      meaning: "Lamp of the worlds",
      urduTranslation: "جہانوں کا چراغ",
      details: "تمام جہانوں کے لیے روشنی",
    ),
    ProphetName(
      id: 99,
      arabic: "خَاتِمُ الْمُرْسَلِينَ",
      transliteration: "Khatim al-Mursalin",
      meaning: "Seal of the Messengers",
      urduTranslation: "مرسلین کی مہر",
      details: "رسولوں کی سلسلے کی تکمیل کرنے والے",
    ),
  ];

  // ── Per-name accent colors (cycles through palette) ─────────────────────
  static const _goldPalette = [
    Color(0xFFD4A843),
    Color(0xFF5B8FCC),
    Color(0xFF5BAA88),
    Color(0xFFCC7755),
    Color(0xFF8B7EC8),
    Color(0xFF4CAFA0),
  ];

  Color _accentFor(int id) => _goldPalette[(id - 1) % _goldPalette.length];

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(
        () => setState(() => _selectedIndex = _tabController.index));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════════════════════════════════════════
  // BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: Column(children: [
        _buildHeader(),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildAllahNamesGrid(),
              _buildProphetNamesGrid(),
              _buildAllProphetsTab(),
            ],
          ),
        ),
      ]),
    );
  }

  // ── HEADER ────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A3060), Color(0xFF0E1625)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          // Islamic geometric bg pattern
          Positioned.fill(child: CustomPaint(painter: _GeoPainter())),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
            child: Column(children: [
              // Back + title row
              Row(children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                    ),
                    child: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: AppColors.darkTextSecondary, size: 16),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('أسماء الله الحسنى',
                            style: TextStyle(
                              fontFamily: _kAr,
                              fontSize: 22,
                              color: AppColors.gold,
                              height: 1.4,
                            )),
                        Text('Asma-ul-Husna · 99 Beautiful Names',
                            style: TextStyles.bodySmallDark
                                .copyWith(fontSize: 11)),
                      ]),
                ),
                // Count badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.gold.withOpacity(0.3)),
                  ),
                  child: Text(
                    _selectedIndex == 0
                        ? '99 اسماء'
                        : _selectedIndex == 1
                            ? '99 نام'
                            : '25 انبیاء',
                    style: const TextStyle(
                      fontFamily: _kUr,
                      color: AppColors.gold,
                      fontSize: 11,
                      height: 1.5,
                    ),
                  ),
                ),
              ]),

              const SizedBox(height: 18),

              // Decorative Arabic Allah
              Center(
                child: Text('ٱللَّهُ',
                    style: TextStyle(
                      fontFamily: _kAr,
                      fontSize: 42,
                      color: AppColors.gold.withOpacity(0.9),
                      height: 1.3,
                      shadows: [
                        Shadow(
                            color: AppColors.gold.withOpacity(0.3),
                            blurRadius: 20),
                      ],
                    )),
              ),

              const SizedBox(height: 16),

              // Tab bar pill
              Container(
                height: 44,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.darkBgCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.darkBorder),
                ),
                child: TabBar(
                  controller: _tabController,
                  labelPadding: EdgeInsets.zero,
                  indicator: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    gradient: const LinearGradient(
                        colors: [AppColors.goldDark, AppColors.gold]),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: AppColors.darkBg,
                  unselectedLabelColor: AppColors.darkTextMuted,
                  labelStyle: TextStyles.buttonMedium.copyWith(fontSize: 11),
                  unselectedLabelStyle:
                      TextStyles.bodySmallDark.copyWith(fontSize: 10),
                  tabs: const [
                    Tab(text: "✨  Allah's Names"),
                    Tab(text: "☪️  Prophet's Names"),
                    Tab(text: "📜  All Prophets"),
                  ],
                ),
              ),

              const SizedBox(height: 14),
            ]),
          ),
        ]),
      ),
    );
  }

  // ── ALLAH NAMES GRID ──────────────────────────────────────────────────────
  Widget _buildAllahNamesGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.88,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: allahNames.length,
      itemBuilder: (_, i) => _AllahNameCard(
        name: allahNames[i],
        accent: _accentFor(allahNames[i].id),
        onTap: () => _showAllahNameSheet(allahNames[i]),
      ),
    );
  }

  // ── PROPHET NAMES GRID ────────────────────────────────────────────────────
  Widget _buildProphetNamesGrid() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.88,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: prophetNames.length,
      itemBuilder: (_, i) => _ProphetNameCard(
        name: prophetNames[i],
        accent: _accentFor(prophetNames[i].id + 3),
        onTap: () => _showProphetNameSheet(prophetNames[i]),
      ),
    );
  }

  // ── ALL PROPHETS TAB ──────────────────────────────────────────────────────
  Widget _buildAllProphetsTab() {
    const quranProphets = [
      ('آدم', 'Adam', 'The first man and prophet'),
      ('إدريس', 'Idris', 'Enoch — the patient one'),
      ('نوح', 'Nuh', 'Noah — prophet of the flood'),
      ('هود', 'Hud', 'Sent to the people of Aad'),
      ('صالح', 'Salih', 'Sent to Thamud'),
      ('إبراهيم', 'Ibrahim', 'The Friend of Allah'),
      ('لوط', 'Lut', 'Lot — nephew of Ibrahim'),
      ('إسماعيل', 'Ismail', 'Father of Arab nations'),
      ('إسحاق', 'Ishaq', 'Isaac — son of Ibrahim'),
      ('يعقوب', 'Yaqub', 'Jacob — Israel'),
      ('يوسف', 'Yusuf', 'Joseph — best of stories'),
      ('أيوب', 'Ayyub', 'Job — the patient one'),
      ('شعيب', "Shu'ayb", 'Sent to Midian'),
      ('موسى', 'Musa', 'Moses — Kalimullah'),
      ('هارون', 'Harun', 'Aaron — brother of Musa'),
      ('داود', 'Dawud', 'David — Zabur was revealed'),
      ('سليمان', 'Sulaiman', 'Solomon — ruled jinn & birds'),
      ('إلياس', 'Ilyas', 'Elijah — sent to Baalites'),
      ('اليسع', "Al-Yasa'", "Elisha — Ilyas's successor"),
      ('يونس', 'Yunus', 'Jonah — of the whale'),
      ('زكريا', 'Zakariya', 'Zechariah — father of Yahya'),
      ('يحيى', 'Yahya', 'John the Baptist'),
      ('عيسى', 'Isa', 'Jesus — son of Maryam'),
      ('ذو الكفل', 'Dhul-Kifl', 'Said to be Ezekiel'),
      ('محمد', 'Muhammad', 'Seal of all prophets ﷺ'),
    ];

    const prophetTypes = [
      ('رسول', 'صحیفے یا کتاب لانے والے', AppColors.fajr),
      ('نبی', 'وحی پانے والے بغیر کتاب', AppColors.asr),
      ('اولوالعزم', 'عظیم صبر والے 5 انبیاء', AppColors.gold),
      ('خاتم النبیین', 'آخری نبی محمد ﷺ', AppColors.maghrib),
    ];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      child: Column(children: [
        // Hero stat card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1C2E4A), Color(0xFF0E1625)],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withOpacity(0.3)),
          ),
          child: Column(children: [
            const Text('١٢٤٠٠٠',
                style: TextStyle(
                  fontFamily: _kAr,
                  fontSize: 52,
                  color: AppColors.gold,
                  height: 1.2,
                )),
            const SizedBox(height: 4),
            const Text('انبیاء کرام علیہم السلام',
                style: TextStyle(
                  fontFamily: _kUr,
                  fontSize: 18,
                  color: AppColors.darkTextPrimary,
                  height: 1.6,
                )),
            const SizedBox(height: 8),
            Text(
              'According to Islamic tradition, Allah sent approximately 124,000 prophets to guide humanity. Each called their people to the Oneness of Allah.',
              textAlign: TextAlign.center,
              style:
                  TextStyles.bodySmallDark.copyWith(height: 1.6, fontSize: 12),
            ),
          ]),
        ),

        const SizedBox(height: 16),

        // Prophet types
        _sectionHeader('نبیوں کی اقسام', 'Types of Prophets'),
        const SizedBox(height: 10),
        ...prophetTypes.map((t) {
          final (ar, ur, color) = t;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.darkBgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.25)),
            ),
            child: Row(children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                    Text(ar,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: _kUr,
                          fontSize: 16,
                          color: color,
                          height: 1.6,
                        )),
                    Text(ur,
                        textDirection: TextDirection.rtl,
                        style: TextStyles.bodySmallDark.copyWith(
                            fontFamily: _kUr, fontSize: 12, height: 1.5)),
                  ])),
            ]),
          );
        }),

        const SizedBox(height: 20),

        // 25 Quran prophets
        _sectionHeader('قرآن کے 25 انبیاء', '25 Prophets in the Quran'),
        const SizedBox(height: 10),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 2.8,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
          ),
          itemCount: quranProphets.length,
          itemBuilder: (_, i) {
            final (ar, en, desc) = quranProphets[i];
            final color = _goldPalette[i % _goldPalette.length];
            return GestureDetector(
              onTap: () => _showProphetInfoSheet(ar, en, desc, color),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.darkBgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withOpacity(0.22)),
                ),
                child: Row(children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      shape: BoxShape.circle,
                      border: Border.all(color: color.withOpacity(0.3)),
                    ),
                    child: Center(
                      child: Text('${i + 1}',
                          style: TextStyle(
                              color: color,
                              fontSize: 9,
                              fontWeight: FontWeight.w700)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(en,
                          style: TextStyles.bodySmallDark.copyWith(
                              fontWeight: FontWeight.w700, fontSize: 11),
                          overflow: TextOverflow.ellipsis),
                      Text(ar,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontFamily: _kAr,
                            color: color,
                            fontSize: 11,
                            height: 1.3,
                          )),
                    ],
                  )),
                ]),
              ),
            );
          },
        ),

        const SizedBox(height: 20),

        // Urdu info block
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.darkBgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.darkBorderGold),
          ),
          child: const Text(
            'اسلامی روایات کے مطابق اللہ نے تقریباً ایک لاکھ چوبیس ہزار نبیوں کو انسانیت کی رہنمائی کے لیے بھیجا۔ قرآن میں صرف 25 انبیاء کے نام ذکر ہیں جبکہ باقی تمام انبیاء کے نام احادیث اور تاریخی ذرائع میں موجود ہیں۔ ہر نبی نے اپنی قوم کو اللہ کی وحدانیت کی طرف بلایا۔',
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontFamily: _kUr,
              fontSize: 15,
              color: AppColors.darkTextSecondary,
              height: 2.0,
            ),
          ),
        ),
      ]),
    );
  }

  // ── ALLAH NAME BOTTOM SHEET ───────────────────────────────────────────────
  void _showAllahNameSheet(AllahName name) {
    final accent = _accentFor(name.id);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AllahNameSheet(name: name, accent: accent),
    );
  }

  // ── PROPHET NAME BOTTOM SHEET ─────────────────────────────────────────────
  void _showProphetNameSheet(ProphetName name) {
    final accent = _accentFor(name.id + 3);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ProphetNameSheet(name: name, accent: accent),
    );
  }

  // ── QURAN PROPHET INFO SHEET ──────────────────────────────────────────────
  void _showProphetInfoSheet(String ar, String en, String desc, Color color) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(12),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.darkBgCardUp,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
                color: AppColors.darkBorder,
                borderRadius: BorderRadius.circular(2)),
          ),
          // Arabic name with glow
          Text(ar,
              style: TextStyle(
                fontFamily: _kAr,
                fontSize: 48,
                color: color,
                height: 1.3,
                shadows: [
                  Shadow(color: color.withOpacity(0.3), blurRadius: 16)
                ],
              )),
          const SizedBox(height: 8),
          Text(en,
              style: TextStyles.heading3Dark
                  .copyWith(color: AppColors.darkTextPrimary)),
          const SizedBox(height: 4),
          Text(desc,
              textAlign: TextAlign.center,
              style: TextStyles.bodyMediumDark.copyWith(height: 1.6)),
          const SizedBox(height: 20),
          // Close button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                gradient:
                    LinearGradient(colors: [color.withOpacity(0.8), color]),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Center(
                child: Text('بند کریں',
                    style: TextStyle(
                      fontFamily: _kUr,
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    )),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  // ── HELPERS ───────────────────────────────────────────────────────────────
  Widget _sectionHeader(String urdu, String en) => Padding(
        padding: const EdgeInsets.only(bottom: 2),
        child: Row(children: [
          Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.goldLight, AppColors.gold]),
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 10),
          Text(urdu,
              style: const TextStyle(
                fontFamily: _kUr,
                fontSize: 15,
                color: AppColors.darkTextPrimary,
                fontWeight: FontWeight.w700,
                height: 1.4,
              )),
          const SizedBox(width: 6),
          Text('· $en', style: TextStyles.bodySmallDark.copyWith(fontSize: 11)),
        ]),
      );
}

// ═══════════════════════════════════════════════════════════════════════════
// ALLAH NAME CARD
// ═══════════════════════════════════════════════════════════════════════════
class _AllahNameCard extends StatelessWidget {
  final AllahName name;
  final Color accent;
  final VoidCallback onTap;
  const _AllahNameCard(
      {required this.name, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.darkBgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withOpacity(0.22)),
          boxShadow: [
            BoxShadow(
                color: accent.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Stack(children: [
          // Subtle number watermark
          Positioned(
            right: 6,
            top: 4,
            child: Text(name.id.toString(),
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: accent.withOpacity(0.06),
                )),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Number chip
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: accent.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text('${name.id}',
                        style: TextStyle(
                            color: accent,
                            fontSize: 9,
                            fontWeight: FontWeight.w800)),
                  ),
                ),

                const SizedBox(height: 7),

                // Arabic name
                Text(name.arabic,
                    style: TextStyle(
                      fontFamily: _kAr,
                      fontSize: 17,
                      color: accent,
                      height: 1.4,
                      shadows: [
                        Shadow(color: accent.withOpacity(0.2), blurRadius: 8)
                      ],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),

                const SizedBox(height: 5),

                // Transliteration
                Text(name.transliteration,
                    style: TextStyles.bodySmallDark.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextSecondary,
                        letterSpacing: 0.2),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),

                const SizedBox(height: 2),

                // Urdu
                Text(name.urduTranslation,
                    style: const TextStyle(
                      fontFamily: _kUr,
                      fontSize: 9,
                      color: AppColors.darkTextMuted,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PROPHET NAME CARD
// ═══════════════════════════════════════════════════════════════════════════
class _ProphetNameCard extends StatelessWidget {
  final ProphetName name;
  final Color accent;
  final VoidCallback onTap;
  const _ProphetNameCard(
      {required this.name, required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.darkBgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withOpacity(0.22)),
          boxShadow: [
            BoxShadow(
                color: accent.withOpacity(0.08),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Stack(children: [
          Positioned(
              right: 6,
              top: 4,
              child: Text('${name.id}',
                  style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: accent.withOpacity(0.06)))),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.12),
                    shape: BoxShape.circle,
                    border: Border.all(color: accent.withOpacity(0.3)),
                  ),
                  child: Center(
                    child: Text('${name.id}',
                        style: TextStyle(
                            color: accent,
                            fontSize: 9,
                            fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 7),
                Text(name.arabic,
                    style: TextStyle(
                      fontFamily: _kAr,
                      fontSize: 17,
                      color: accent,
                      height: 1.4,
                      shadows: [
                        Shadow(color: accent.withOpacity(0.2), blurRadius: 8)
                      ],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 5),
                Text(name.transliteration,
                    style: TextStyles.bodySmallDark.copyWith(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextSecondary,
                        letterSpacing: 0.2),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(name.urduTranslation,
                    style: const TextStyle(
                      fontFamily: _kUr,
                      fontSize: 9,
                      color: AppColors.darkTextMuted,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// ALLAH NAME DETAIL BOTTOM SHEET
// ═══════════════════════════════════════════════════════════════════════════
class _AllahNameSheet extends StatelessWidget {
  final AllahName name;
  final Color accent;
  const _AllahNameSheet({required this.name, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.darkBgCardUp,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent.withOpacity(0.35)),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 22),
              decoration: BoxDecoration(
                  color: AppColors.darkBorder,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),

          // Number badge + Arabic name
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: accent.withOpacity(0.4)),
            ),
            child: Center(
                child: Text('${name.id}',
                    style: TextStyle(
                        color: accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w800))),
          ),
          const SizedBox(height: 16),

          // Arabic name BIG with glow
          Text(name.arabic,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _kAr,
                fontSize: 46,
                color: accent,
                height: 1.4,
                shadows: [
                  Shadow(color: accent.withOpacity(0.35), blurRadius: 24),
                ],
              )),

          const SizedBox(height: 10),

          // Transliteration
          Text(name.transliteration,
              style: TextStyles.heading2Dark.copyWith(
                  letterSpacing: 0.5, color: AppColors.darkTextPrimary)),

          const SizedBox(height: 6),

          // Urdu translation
          Text(name.urduTranslation,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: _kUr,
                fontSize: 20,
                color: AppColors.darkTextSecondary,
                height: 1.7,
              )),

          const SizedBox(height: 20),

          // Gold divider
          _goldDivider(accent),
          const SizedBox(height: 20),

          // Meaning section
          _infoBlock(
            icon: Icons.translate_rounded,
            label: 'Meaning',
            labelUr: 'معنی',
            color: accent,
            child: Text(name.meaning,
                textAlign: TextAlign.center,
                style: TextStyles.bodyLargeDark
                    .copyWith(fontStyle: FontStyle.italic, height: 1.6)),
          ),

          const SizedBox(height: 14),

          // Benefit section
          _infoBlock(
            icon: Icons.auto_awesome_rounded,
            label: 'Virtue & Benefit',
            labelUr: 'فضیلت و فائدہ',
            color: accent,
            child: Column(children: [
              // Urdu benefit (RTL)
              Text(name.benefit,
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: _kUr,
                    fontSize: 15,
                    color: AppColors.darkTextPrimary,
                    height: 2.0,
                  )),
            ]),
          ),

          const SizedBox(height: 14),

          // Dhikr recommendation
          _infoBlock(
            icon: Icons.repeat_rounded,
            label: 'Dhikr',
            labelUr: 'ذکر',
            color: accent,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('یا  ',
                  style: TextStyle(
                    fontFamily: _kUr,
                    fontSize: 16,
                    color: AppColors.darkTextMuted,
                    height: 1.5,
                  )),
              Text(name.arabic,
                  style: TextStyle(
                    fontFamily: _kAr,
                    fontSize: 26,
                    color: accent,
                    height: 1.5,
                  )),
            ]),
          ),

          const SizedBox(height: 24),

          // Close button
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.goldDark, AppColors.gold]),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.gold.withOpacity(0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: const Center(
                child: Text('بند کریں',
                    style: TextStyle(
                      fontFamily: _kUr,
                      color: AppColors.darkBg,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    )),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// PROPHET NAME DETAIL BOTTOM SHEET
// ═══════════════════════════════════════════════════════════════════════════
class _ProphetNameSheet extends StatelessWidget {
  final ProphetName name;
  final Color accent;
  const _ProphetNameSheet({required this.name, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.darkBgCardUp,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent.withOpacity(0.35)),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 22),
              decoration: BoxDecoration(
                  color: AppColors.darkBorder,
                  borderRadius: BorderRadius.circular(2)),
            ),
          ),

          // Number badge
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: accent.withOpacity(0.4)),
            ),
            child: Center(
                child: Text('${name.id}',
                    style: TextStyle(
                        color: accent,
                        fontSize: 16,
                        fontWeight: FontWeight.w800))),
          ),
          const SizedBox(height: 16),

          // Arabic name
          Text(name.arabic,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _kAr,
                fontSize: 46,
                color: accent,
                height: 1.4,
                shadows: [
                  Shadow(color: accent.withOpacity(0.35), blurRadius: 24)
                ],
              )),

          const SizedBox(height: 10),

          Text(name.transliteration,
              style: TextStyles.heading2Dark.copyWith(
                  letterSpacing: 0.5, color: AppColors.darkTextPrimary)),

          const SizedBox(height: 6),

          Text(name.urduTranslation,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: _kUr,
                fontSize: 20,
                color: AppColors.darkTextSecondary,
                height: 1.7,
              )),

          const SizedBox(height: 20),
          _goldDivider(accent),
          const SizedBox(height: 20),

          // Meaning
          _infoBlock(
            icon: Icons.translate_rounded,
            label: 'Meaning',
            labelUr: 'معنی',
            color: accent,
            child: Text(name.meaning,
                textAlign: TextAlign.center,
                style: TextStyles.bodyLargeDark
                    .copyWith(fontStyle: FontStyle.italic, height: 1.6)),
          ),

          const SizedBox(height: 14),

          // Details
          _infoBlock(
            icon: Icons.info_outline_rounded,
            label: 'Details',
            labelUr: 'تفصیل',
            color: accent,
            child: Text(name.details,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontFamily: _kUr,
                  fontSize: 15,
                  color: AppColors.darkTextPrimary,
                  height: 2.0,
                )),
          ),

          const SizedBox(height: 14),

          // Durood reminder
          _infoBlock(
            icon: Icons.favorite_rounded,
            label: 'Durood',
            labelUr: 'درود',
            color: accent,
            child: Column(children: [
              Text('اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: _kAr,
                    fontSize: 20,
                    color: accent,
                    height: 1.8,
                  )),
              const SizedBox(height: 4),
              const Text('نبی ﷺ پر درود بھیجیں',
                  style: TextStyle(
                    fontFamily: _kUr,
                    fontSize: 13,
                    color: AppColors.darkTextMuted,
                    height: 1.5,
                  )),
            ]),
          ),

          const SizedBox(height: 24),

          // Close
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 15),
              decoration: BoxDecoration(
                gradient:
                    LinearGradient(colors: [accent.withOpacity(0.8), accent]),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: accent.withOpacity(0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 4)),
                ],
              ),
              child: const Center(
                child: Text('بند کریں',
                    style: TextStyle(
                      fontFamily: _kUr,
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    )),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// SHARED HELPERS
// ══════════════════════════════════════════════════════════════════════════

Widget _goldDivider(Color c) => Row(children: [
      Expanded(child: Divider(color: c.withOpacity(0.25))),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('✦',
              style: TextStyle(color: c.withOpacity(0.6), fontSize: 12))),
      Expanded(child: Divider(color: c.withOpacity(0.25))),
    ]);

Widget _infoBlock({
  required IconData icon,
  required String label,
  required String labelUr,
  required Color color,
  required Widget child,
}) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.darkBgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: color.withOpacity(0.2)),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      // Label row
      Row(children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyles.label
                .copyWith(color: color, fontSize: 9, letterSpacing: 1.2)),
        const Spacer(),
        Text(labelUr,
            style: const TextStyle(
              fontFamily: _kUr,
              color: AppColors.darkTextMuted,
              fontSize: 10,
              height: 1.4,
            )),
      ]),
      const SizedBox(height: 12),
      child,
    ]),
  );
}

// ══════════════════════════════════════════════════════════════════════════
// GEOMETRIC PAINTER — header background
// ══════════════════════════════════════════════════════════════════════════
class _GeoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD4A843).withOpacity(0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;
    const sp = 52.0;
    for (double x = 0; x < size.width + sp; x += sp) {
      for (double y = 0; y < size.height + sp; y += sp) {
        _star(canvas, paint, Offset(x, y), 7.0);
      }
    }
  }

  void _star(Canvas canvas, Paint p, Offset c, double r) {
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final a = math.pi * i / 8 - math.pi / 2;
      final rad = i.isEven ? r : r * 0.42;
      final pt = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      i == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter old) => false;
}
