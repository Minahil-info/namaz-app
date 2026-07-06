import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _selectedIndex = _tabController.index;
      });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 173, 145, 107),
      body: Column(
        children: [
          // Top Header with Gradient
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color.fromARGB(255, 44, 31, 20),
                  Color.fromARGB(255, 110, 85, 66),
                ],
              ),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.brown.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  right: 20,
                  top: 50,
                  child: Opacity(
                    opacity: 0.1,
                    child: Text("ٱللَّهُ",
                        style: GoogleFonts.amiri(
                            fontSize: 80, color: Colors.white)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 50),
                  child: Column(
                    children: [
                      Text("أسماء الله الحسنى",
                          style: GoogleFonts.amiri(
                              fontSize: 32,
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text("Asma-ul-Husna - 99 Beautiful Names",
                          style: GoogleFonts.poppins(
                              fontSize: 14, color: Colors.amber[100])),
                      const SizedBox(height: 20),
                      Container(
                        width: 300,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(25),
                          border:
                              Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            borderRadius: BorderRadius.circular(25),
                            gradient: const LinearGradient(
                              colors: [
                                Color.fromARGB(255, 105, 82, 56),
                                Color.fromARGB(255, 184, 151, 120),
                              ],
                            ),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.white.withOpacity(0.7),
                          labelStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          tabs: const [
                            Tab(text: "Allah's Names"),
                            Tab(text: "Prophet's Names"),
                            Tab(text: "All Prophets"),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Main Content Area
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 1: Allah's Names
                _buildAllahNamesGrid(),

                // Tab 2: Prophet's Names
                _buildProphetNamesGrid(),

                // Tab 3: 124000 Prophets
                _buildAllProphetsScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllahNamesGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.9,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: allahNames.length,
        itemBuilder: (context, index) {
          final name = allahNames[index];
          return _buildAllahNameBubble(name);
        },
      ),
    );
  }

  Widget _buildAllahNameBubble(AllahName name) {
    return GestureDetector(
      onTap: () {
        _showNameDetailDialog(name);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.amber.shade50,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.brown.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.amber.shade100, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.amber.shade50,
                child: Text(
                  name.id.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name.arabic,
                style: GoogleFonts.amiri(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4A3728),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                name.transliteration,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.brown.shade700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name.urduTranslation,
                style: GoogleFonts.notoNaskhArabic(
                  fontSize: 9,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProphetNamesGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          childAspectRatio: 0.9,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: prophetNames.length,
        itemBuilder: (context, index) {
          final name = prophetNames[index];
          return _buildProphetNameBubble(name);
        },
      ),
    );
  }

  Widget _buildProphetNameBubble(ProphetName name) {
    return GestureDetector(
      onTap: () {
        _showProphetNameDetailDialog(name);
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.green.shade50,
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.green.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.green.shade100, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: Colors.green.shade50,
                child: Text(
                  name.id.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name.arabic,
                style: GoogleFonts.amiri(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1B5E20),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                name.transliteration,
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.green.shade800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name.urduTranslation,
                style: GoogleFonts.notoNaskhArabic(
                  fontSize: 9,
                  color: Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAllProphetsScreen() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(Icons.group, size: 60, color: Colors.brown),
            const SizedBox(height: 20),
            Text(
              "124,000 Prophets",
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "According to Islamic tradition, Allah sent approximately 124,000 prophets to guide humanity.",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Column(
                children: [
                  const Icon(Icons.info_outline, color: Colors.blue, size: 30),
                  const SizedBox(height: 15),
                  Text(
                    "25 Prophets Mentioned in Quran",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      "Adam (آدم)",
                      "Idris (إدريس)",
                      "Nuh (نوح)",
                      "Hud (هود)",
                      "Salih (صالح)",
                      "Ibrahim (إبراهيم)",
                      "Lut (لوط)",
                      "Ismail (إسماعيل)",
                      "Ishaq (إسحاق)",
                      "Yaqub (يعقوب)",
                      "Yusuf (يوسف)",
                      "Ayyub (أيوب)",
                      "Shu'ayb (شعيب)",
                      "Musa (موسى)",
                      "Harun (هارون)",
                      "Dawud (داود)",
                      "Sulaiman (سليمان)",
                      "Ilyas (إلياس)",
                      "Al-Yasa (اليسع)",
                      "Yunus (يونس)",
                      "Zakariya (زكريا)",
                      "Yahya (يحيى)",
                      "Isa (عيسى)",
                      "Muhammad (محمد)",
                    ]
                        .map((name) => Chip(
                              label: Text(name,
                                  style: GoogleFonts.poppins(fontSize: 12)),
                              backgroundColor: Colors.white,
                              side: BorderSide(color: Colors.blue.shade200),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Text(
              "اسلامی روایات کے مطابق اللہ نے تقریباً 1,24,000 نبیوں کو انسانیت کی رہنمائی کے لیے بھیجا۔ قرآن میں صرف 25 انبیاء کے نام ذکر ہیں جبکہ باقی تمام انبیاء کے نام احادیث اور تاریخی ذرائع میں موجود ہیں۔ ہر نبی نے اپنی قوم کو اللہ کی وحدانیت کی طرف بلایا۔",
              textAlign: TextAlign.center,
              style: GoogleFonts.notoNaskhArabic(
                fontSize: 16,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.green.shade200),
              ),
              child: Column(
                children: [
                  Text(
                    "نبیوں کی اقسام",
                    style: GoogleFonts.notoNaskhArabic(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      "رسول (کتاب والے)",
                      "نبی (بغیر کتاب کے)",
                      "اولوالعزم (عظیم صبر والے)",
                      "صحف والے نبی",
                      "زبور والے نبی",
                      "تورات والے نبی",
                      "انجیل والے نبی",
                      "قرآن والے نبی",
                    ]
                        .map((type) => Chip(
                              label: Text(type,
                                  style: GoogleFonts.notoNaskhArabic(
                                      fontSize: 12)),
                              backgroundColor: Colors.white,
                              side: BorderSide(color: Colors.green.shade300),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNameDetailDialog(AllahName name) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.amber.shade50,
                Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name.arabic,
                style: GoogleFonts.amiri(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF4A3728),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                name.transliteration,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown.shade800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                name.urduTranslation,
                style: GoogleFonts.notoNaskhArabic(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
              ),
              const Divider(height: 30),
              Text(
                "Meaning: ${name.meaning}",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Column(
                  children: [
                    Text(
                      "Benefit & Virtue",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      name.benefit,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: Text(
                    "Close",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProphetNameDetailDialog(ProphetName name) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        child: Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.green.shade50,
                Colors.white,
              ],
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                name.arabic,
                style: GoogleFonts.amiri(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                name.transliteration,
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                name.urduTranslation,
                style: GoogleFonts.notoNaskhArabic(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
              ),
              const Divider(height: 30),
              Text(
                "Meaning: ${name.meaning}",
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.green.shade100),
                ),
                child: Column(
                  children: [
                    Text(
                      "Details",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade900,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      name.details,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade700,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: Text(
                    "Close",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
