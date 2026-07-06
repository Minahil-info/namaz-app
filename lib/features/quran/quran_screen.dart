import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/text_styles.dart';
import 'quran_reader_screen.dart';

// ═══════════════════════════════════════════════════════
// FONT CONSTANTS
// ═══════════════════════════════════════════════════════
const kFontArabic = 'AlMajeed'; // assets/fonts/Al_Majeed.ttf
const kFontUrdu = 'Nastaliq'; // assets/fonts/Nastaliq-Regular.ttf

// ═══════════════════════════════════════════════════════
// MODELS
// ═══════════════════════════════════════════════════════
class SurahMeta {
  final int number, totalAyahs, juzStart;
  final String name, arabicName, meaning, revelation;
  const SurahMeta(
      {required this.number,
      required this.name,
      required this.arabicName,
      required this.meaning,
      required this.totalAyahs,
      required this.revelation,
      required this.juzStart});
}

class JuzMeta {
  final int number, startSurahNo, startAyah;
  final String arabicName, startSurah;
  const JuzMeta(
      {required this.number,
      required this.arabicName,
      required this.startSurah,
      required this.startSurahNo,
      required this.startAyah});
}

class IslamicItem {
  final String title, titleAr, arabic, urdu, english;
  const IslamicItem(
      {required this.title,
      required this.titleAr,
      required this.arabic,
      required this.urdu,
      this.english = ''});
}

// ═══════════════════════════════════════════════════════
// EMBEDDED DATA — 4 Qul, 6 Kalimas, Durood
// (always works — no JSON files needed)
// ═══════════════════════════════════════════════════════
const kFourQul = [
  IslamicItem(
    title: 'Surah Al-Kafirun',
    titleAr: 'الكافرون',
    arabic:
        'قُلۡ يَـٰٓأَيُّهَا ٱلۡكَـٰفِرُونَ ١  لَآ أَعۡبُدُ مَا تَعۡبُدُونَ ٢  وَلَآ أَنتُمۡ عَـٰبِدُونَ مَآ أَعۡبُدُ ٣  وَلَآ أَنَا۠ عَابِدٌ مَّا عَبَدتُّمۡ ٤  وَلَآ أَنتُمۡ عَـٰبِدُونَ مَآ أَعۡبُدُ ٥  لَكُمۡ دِينُكُمۡ وَلِىَ دِينِ ٦',
    urdu:
        'کہو اے کافرو! میں اس کی عبادت نہیں کرتا جس کی تم عبادت کرتے ہو۔ اور نہ تم اس کی عبادت کرنے والے ہو جس کی میں عبادت کرتا ہوں۔ اور نہ میں ان کی عبادت کرنے والا ہوں جن کی تم نے عبادت کی۔ اور نہ تم اس کی عبادت کرنے والے ہو جس کی میں عبادت کرتا ہوں۔ تمہارا دین تمہارے لیے اور میرا دین میرے لیے۔',
    english:
        'Say: O disbelievers! I worship not that which ye worship. Nor worship ye that which I worship. And I shall not worship that which ye worship. Nor will ye worship that which I worship. Unto you your religion, and unto me my religion.',
  ),
  IslamicItem(
    title: 'Surah Al-Ikhlas',
    titleAr: 'الإخلاص',
    arabic:
        'قُلۡ هُوَ ٱللَّهُ أَحَدٌ ١  ٱللَّهُ ٱلصَّمَدُ ٢  لَمۡ يَلِدۡ وَلَمۡ يُولَدۡ ٣  وَلَمۡ يَكُن لَّهُۥ كُفُوًا أَحَدٌ ٤',
    urdu:
        'کہو وہ اللہ ایک ہے۔ اللہ بے نیاز ہے۔ نہ اس کی کوئی اولاد ہے اور نہ وہ کسی کی اولاد ہے۔ اور اس کے برابر کوئی نہیں۔',
    english:
        'Say: He is Allah, the One! Allah, the eternally Besought of all! He begetteth not nor was begotten. And there is none comparable unto Him.',
  ),
  IslamicItem(
    title: 'Surah Al-Falaq',
    titleAr: 'الفلق',
    arabic:
        'قُلۡ أَعُوذُ بِرَبِّ ٱلۡفَلَقِ ١  مِن شَرِّ مَا خَلَقَ ٢  وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ ٣  وَمِن شَرِّ ٱلنَّفَّـٰثَـٰتِ فِى ٱلۡعُقَدِ ٤  وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ ٥',
    urdu:
        'کہو میں صبح کے رب کی پناہ مانگتا ہوں۔ اس کی ہر مخلوق کی برائی سے۔ اور اندھیری رات کی برائی سے جب وہ چھا جائے۔ اور گرہوں میں پھونکنے والیوں کی برائی سے۔ اور حسد کرنے والے کی برائی سے جب وہ حسد کرے۔',
    english:
        'Say: I seek refuge in the Lord of the Daybreak. From the evil of that which He created. From the evil of the darkness when it is intense. From the evil of malignant witchcraft. From the evil of the envier when he envies.',
  ),
  IslamicItem(
    title: 'Surah An-Nas',
    titleAr: 'الناس',
    arabic:
        'قُلۡ أَعُوذُ بِرَبِّ ٱلنَّاسِ ١  مَلِكِ ٱلنَّاسِ ٢  إِلَـٰهِ ٱلنَّاسِ ٣  مِن شَرِّ ٱلۡوَسۡوَاسِ ٱلۡخَنَّاسِ ٤  ٱلَّذِى يُوَسۡوِسُ فِى صُدُورِ ٱلنَّاسِ ٥  مِنَ ٱلۡجِنَّةِ وَٱلنَّاسِ ٦',
    urdu:
        'کہو میں لوگوں کے رب کی پناہ مانگتا ہوں۔ لوگوں کے بادشاہ کی۔ لوگوں کے معبود کی۔ وسوسہ ڈالنے والے پیچھے ہٹنے والے کی برائی سے۔ جو لوگوں کے سینوں میں وسوسہ ڈالتا ہے۔ جنوں میں سے ہو یا انسانوں میں سے۔',
    english:
        'Say: I seek refuge in the Lord of mankind. The King of mankind. The God of mankind. From the evil of the sneaking whisperer. Who whispereth in the hearts of mankind. Of the jinn and of mankind.',
  ),
];

const kSixKalimas = [
  IslamicItem(
    title: '1st Kalima — Tayyibah',
    titleAr: 'کلمہ طیبہ',
    arabic: 'لَآ اِلٰهَ اِلَّا اللهُ مُحَمَّدٌ رَّسُوْلُ اللهِ',
    urdu: 'اللہ کے سوا کوئی معبود نہیں، محمد ﷺ اللہ کے رسول ہیں',
    english: 'There is no god but Allah, Muhammad is the Messenger of Allah.',
  ),
  IslamicItem(
    title: '2nd Kalima — Shahadah',
    titleAr: 'کلمہ شہادت',
    arabic:
        'اَشْهَدُ اَنْ لَّآ اِلٰهَ اِلَّا اللهُ وَحْدَهٗ لَا شَرِيْكَ لَهٗ وَاَشْهَدُ اَنَّ مُحَمَّدًا عَبْدُهٗ وَرَسُوْلُهٗ',
    urdu:
        'میں گواہی دیتا ہوں کہ اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے اس کا کوئی شریک نہیں، اور میں گواہی دیتا ہوں کہ محمد ﷺ اس کے بندے اور رسول ہیں',
    english:
        'I testify that there is no god but Allah, He is alone, He has no partner. And I testify that Muhammad is His servant and messenger.',
  ),
  IslamicItem(
    title: '3rd Kalima — Tamjeed',
    titleAr: 'کلمہ تمجید',
    arabic:
        'سُبْحَانَ اللهِ وَالْحَمْدُ لِلّٰهِ وَلَآ اِلٰهَ اِلَّا اللهُ وَاللهُ اَكْبَرُ وَلَا حَوْلَ وَلَا قُوَّةَ اِلَّا بِاللهِ الْعَلِيِّ الْعَظِيْمِ',
    urdu:
        'اللہ پاک ہے، تمام تعریف اللہ کے لیے ہے، اللہ کے سوا کوئی معبود نہیں، اللہ سب سے بڑا ہے، اور کوئی طاقت و قوت نہیں مگر اللہ بلند و عظیم کی طرف سے',
    english:
        'Glory be to Allah, all praise be to Allah, there is no god but Allah, Allah is the Greatest, and there is no power or strength except with Allah the Exalted, the Mighty.',
  ),
  IslamicItem(
    title: '4th Kalima — Tawheed',
    titleAr: 'کلمہ توحید',
    arabic:
        'لَآ اِلٰهَ اِلَّا اللهُ وَحْدَهٗ لَا شَرِيْكَ لَهٗ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ يُحْيٖ وَيُمِيْتُ وَهُوَ حَيٌّ لَّا يَمُوْتُ اَبَدًا اَبَدًا ذُوالْجَلَالِ وَالْاِكْرَامِ بِيَدِهِ الْخَيْرُ وَهُوَ عَلٰى كُلِّ شَيْءٍ قَدِيْرٌ',
    urdu:
        'اللہ کے سوا کوئی معبود نہیں وہ اکیلا ہے اس کا کوئی شریک نہیں، اسی کی بادشاہی ہے اور اسی کے لیے تمام تعریف ہے، وہ زندہ کرتا ہے اور مارتا ہے اور وہ ہمیشہ زندہ ہے نہیں مرے گا کبھی بھی، جلال اور بزرگی والا ہے، اس کے ہاتھ میں بھلائی ہے اور وہ ہر چیز پر قادر ہے',
    english:
        'There is no god but Allah, He is alone, no partner to Him. His is the kingdom and His is the praise. He gives life and He causes death. And He lives and does not die, forever. Owner of Majesty and Honour. In His hand is all goodness and He is over all things Powerful.',
  ),
  IslamicItem(
    title: '5th Kalima — Istighfar',
    titleAr: 'کلمہ استغفار',
    arabic:
        'اَسْتَغْفِرُ اللهَ رَبِّيْ مِنْ كُلِّ ذَنْبٍ اَذْنَبْتُهٗ عَمَدًا اَوْ خَطَأً سِرًّا اَوْ عَلَانِيَةً وَّاَتُوْبُ اِلَيْهِ مِنَ الذَّنْبِ الَّذِيْ اَعْلَمُ وَمِنَ الذَّنْبِ الَّذِيْ لَآ اَعْلَمُ',
    urdu:
        'میں اللہ سے جو میرا رب ہے معافی مانگتا ہوں ہر اس گناہ سے جو میں نے کیا جانتے بوجھتے یا بھول سے، چھپ کر یا ظاہر میں، اور میں اس کی طرف توبہ کرتا ہوں اس گناہ سے جو میں جانتا ہوں اور جو میں نہیں جانتا',
    english:
        'I seek forgiveness from Allah, my Lord, from every sin I committed knowingly or unknowingly, secretly or openly, and I turn to Him in repentance from the sin that I know and from the sin that I do not know.',
  ),
  IslamicItem(
    title: '6th Kalima — Radd-e-Kufr',
    titleAr: 'ردّ کفر',
    arabic:
        'اَللّٰهُمَّ اِنِّيْ اَعُوْذُبِكَ مِنْ اَنْ اُشْرِكَ بِكَ شَيْئًا وَّاَنَا اَعْلَمُ بِهٖ وَاَسْتَغْفِرُكَ لِمَا لَآ اَعْلَمُ بِهٖ تُبْتُ عَنْهُ وَتَبَرَّأْتُ مِنَ الْكُفْرِ وَالشِّرْكِ وَالْكِذْبِ وَالْغِيْبَةِ وَالْبِدْعَةِ وَالنَّمِيْمَةِ وَالْفَوَاحِشِ وَالْبُهْتَانِ',
    urdu:
        'اے اللہ! میں تیری پناہ مانگتا ہوں اس بات سے کہ تیرے ساتھ کسی کو جانتے بوجھتے شریک کروں، اور تجھ سے معافی مانگتا ہوں اس شرک کے لیے جو مجھے معلوم نہیں، میں نے اس سے توبہ کی اور کفر، شرک، جھوٹ، غیبت، بدعت، چغلی، بے حیائی اور بہتان سے بری ہوں',
    english:
        'O Allah! I seek refuge in You from knowingly associating partners with You, and I seek Your forgiveness for the shirk I am unaware of. I have repented from it and disavowed myself from disbelief, polytheism, lies, backbiting, innovation, slander, immodesty and false accusation.',
  ),
];

const kDurood = [
  IslamicItem(
    title: 'Durood Ibrahim',
    titleAr: 'دُرود اِبراہیم',
    arabic:
        'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ وَّعَلٰى اٰلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلٰى اِبْرَاهِيْمَ وَعَلٰى اٰلِ اِبْرَاهِيْمَ اِنَّكَ حَمِيْدٌ مَّجِيْدٌ اَللّٰهُمَّ بَارِكْ عَلٰى مُحَمَّدٍ وَّعَلٰى اٰلِ مُحَمَّدٍ كَمَا بَارَكْتَ عَلٰى اِبْرَاهِيْمَ وَعَلٰى اٰلِ اِبْرَاهِيْمَ اِنَّكَ حَمِيْدٌ مَّجِيْدٌ',
    urdu:
        'اے اللہ! رحمت نازل فرما محمد ﷺ پر اور محمد ﷺ کی آل پر جیسا کہ تو نے رحمت نازل فرمائی ابراہیم علیہ السلام پر اور ابراہیم علیہ السلام کی آل پر، بے شک تو تعریف کیا گیا بزرگی والا ہے۔ اے اللہ! برکت نازل فرما محمد ﷺ پر اور محمد ﷺ کی آل پر جیسے تو نے برکت نازل فرمائی ابراہیم علیہ السلام پر اور ان کی آل پر، بے شک تو تعریف کیا گیا بزرگی والا ہے',
    english:
        'O Allah! Send blessings upon Muhammad and upon the family of Muhammad, as You sent blessings upon Ibrahim and upon the family of Ibrahim. Verily You are Praiseworthy, Glorious. O Allah! Send blessings upon Muhammad and upon the family of Muhammad, as You blessed Ibrahim and the family of Ibrahim. Verily You are Praiseworthy, Glorious.',
  ),
  IslamicItem(
    title: 'Durood Taj',
    titleAr: 'دُرود تاج',
    arabic:
        'اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا وَمَوْلَانَا مُحَمَّدٍ صَاحِبِ التَّاجِ وَالْمِعْرَاجِ وَالْبُرَاقِ وَالْعَلَمِ دَافِعِ الْبَلَاءِ وَالْوَبَاءِ وَالْقَحْطِ وَالْمَرَضِ وَالْاَلَمِ',
    urdu:
        'اے اللہ! رحمت نازل فرما ہمارے سردار اور مولا محمد ﷺ پر جو تاج، معراج، براق اور علم والے ہیں، بلاء، وباء، قحط، بیماری اور تکلیف دور کرنے والے ہیں',
    english:
        'O Allah! Send blessings upon our master and protector Muhammad, the owner of the crown and the ascension, the Buraq and the Banner, the one who dispels calamities, epidemics, drought, sickness and pain.',
  ),
  IslamicItem(
    title: 'Durood Tunajjina',
    titleAr: 'دُرود تُنجّینا',
    arabic:
        'اَللّٰهُمَّ صَلِّ عَلٰى سَيِّدِنَا مُحَمَّدٍ صَلٰوةً تُنَجِّيْنَا بِهَا مِنْ جَمِيْعِ الْاَهْوَالِ وَالْاٰفَاتِ وَتَقْضِيْ لَنَا بِهَا جَمِيْعَ الْحَاجَاتِ وَتُطَهِّرُنَا بِهَا مِنْ جَمِيْعِ السَّيِّاٰتِ وَتَرْفَعُنَا بِهَا عِنْدَكَ اَعْلَى الدَّرَجَاتِ وَتُبَلِّغُنَا بِهَا اَقْصَى الْغَايَاتِ مِنْ جَمِيْعِ الْخَيْرَاتِ فِيْ الْحَيٰوةِ وَبَعْدَ الْمَمَاتِ',
    urdu:
        'اے اللہ! ہمارے سردار محمد ﷺ پر ایسی رحمت نازل فرما جس کے ذریعہ ہم تمام خوف اور آفتوں سے نجات پائیں، جس کے ذریعہ ہماری تمام حاجات پوری ہوں، جس کے ذریعہ ہم تمام گناہوں سے پاک ہوں، جس کے ذریعہ ہم تیرے ہاں بلند درجے پائیں، اور جس کے ذریعہ ہم زندگی اور موت کے بعد تمام بھلائیوں کی آخری حد تک پہنچیں',
    english:
        'O Allah, send upon our Master Muhammad such prayers by which You save us from all fears and calamities, by which You fulfill all our needs, by which You purify us from all sins, by which You raise us to the highest ranks with You, and by which You cause us to reach the utmost limits of all good, in this life and after death.',
  ),
  IslamicItem(
    title: 'Durood Muqaddas',
    titleAr: 'دُرود مُقدَّس',
    arabic:
        'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ النَّبِيِّ الْاُمِّيِّ وَعَلٰى اٰلِهٖ وَصَحْبِهٖ وَسَلِّمْ تَسْلِيْمًا',
    urdu:
        'اے اللہ! رحمت نازل فرما محمد ﷺ نبی امی پر اور ان کی آل پر اور ان کے صحابہ پر اور سلام بھیج بار بار',
    english:
        'O Allah, send blessings upon Muhammad, the unlettered Prophet, and upon his family and companions, and salute him with the most perfect salutation.',
  ),
  IslamicItem(
    title: 'Durood-e-Nabi',
    titleAr: 'دُرود نبی',
    arabic: 'صَلَّى اللهُ عَلَيْهِ وَسَلَّمَ',
    urdu: 'اللہ تعالیٰ ان پر رحمت اور سلامتی نازل فرمائے',
    english: 'May Allah send blessings and peace upon him.',
  ),
];

// ═══════════════════════════════════════════════════════
// 114 SURAHS METADATA
// ═══════════════════════════════════════════════════════
const List<SurahMeta> kSurahs = [
  SurahMeta(
      number: 1,
      name: 'Al-Fatihah',
      arabicName: 'الفاتحة',
      meaning: 'The Opening',
      totalAyahs: 7,
      revelation: 'Meccan',
      juzStart: 1),
  SurahMeta(
      number: 2,
      name: 'Al-Baqarah',
      arabicName: 'البقرة',
      meaning: 'The Cow',
      totalAyahs: 286,
      revelation: 'Medinan',
      juzStart: 1),
  SurahMeta(
      number: 3,
      name: 'Aal-E-Imran',
      arabicName: 'آل عمران',
      meaning: 'Family of Imran',
      totalAyahs: 200,
      revelation: 'Medinan',
      juzStart: 3),
  SurahMeta(
      number: 4,
      name: 'An-Nisa',
      arabicName: 'النساء',
      meaning: 'The Women',
      totalAyahs: 176,
      revelation: 'Medinan',
      juzStart: 4),
  SurahMeta(
      number: 5,
      name: 'Al-Maidah',
      arabicName: 'المائدة',
      meaning: 'The Table Spread',
      totalAyahs: 120,
      revelation: 'Medinan',
      juzStart: 6),
  SurahMeta(
      number: 6,
      name: 'Al-Anam',
      arabicName: 'الأنعام',
      meaning: 'The Cattle',
      totalAyahs: 165,
      revelation: 'Meccan',
      juzStart: 7),
  SurahMeta(
      number: 7,
      name: 'Al-Araf',
      arabicName: 'الأعراف',
      meaning: 'The Heights',
      totalAyahs: 206,
      revelation: 'Meccan',
      juzStart: 8),
  SurahMeta(
      number: 8,
      name: 'Al-Anfal',
      arabicName: 'الأنفال',
      meaning: 'Spoils of War',
      totalAyahs: 75,
      revelation: 'Medinan',
      juzStart: 9),
  SurahMeta(
      number: 9,
      name: 'At-Tawbah',
      arabicName: 'التوبة',
      meaning: 'The Repentance',
      totalAyahs: 129,
      revelation: 'Medinan',
      juzStart: 10),
  SurahMeta(
      number: 10,
      name: 'Yunus',
      arabicName: 'يونس',
      meaning: 'Jonah',
      totalAyahs: 109,
      revelation: 'Meccan',
      juzStart: 11),
  SurahMeta(
      number: 11,
      name: 'Hud',
      arabicName: 'هود',
      meaning: 'Hud',
      totalAyahs: 123,
      revelation: 'Meccan',
      juzStart: 11),
  SurahMeta(
      number: 12,
      name: 'Yusuf',
      arabicName: 'يوسف',
      meaning: 'Joseph',
      totalAyahs: 111,
      revelation: 'Meccan',
      juzStart: 12),
  SurahMeta(
      number: 13,
      name: 'Ar-Rad',
      arabicName: 'الرعد',
      meaning: 'The Thunder',
      totalAyahs: 43,
      revelation: 'Medinan',
      juzStart: 13),
  SurahMeta(
      number: 14,
      name: 'Ibrahim',
      arabicName: 'إبراهيم',
      meaning: 'Abraham',
      totalAyahs: 52,
      revelation: 'Meccan',
      juzStart: 13),
  SurahMeta(
      number: 15,
      name: 'Al-Hijr',
      arabicName: 'الحجر',
      meaning: 'The Rocky Tract',
      totalAyahs: 99,
      revelation: 'Meccan',
      juzStart: 14),
  SurahMeta(
      number: 16,
      name: 'An-Nahl',
      arabicName: 'النحل',
      meaning: 'The Bee',
      totalAyahs: 128,
      revelation: 'Meccan',
      juzStart: 14),
  SurahMeta(
      number: 17,
      name: 'Al-Isra',
      arabicName: 'الإسراء',
      meaning: 'The Night Journey',
      totalAyahs: 111,
      revelation: 'Meccan',
      juzStart: 15),
  SurahMeta(
      number: 18,
      name: 'Al-Kahf',
      arabicName: 'الكهف',
      meaning: 'The Cave',
      totalAyahs: 110,
      revelation: 'Meccan',
      juzStart: 15),
  SurahMeta(
      number: 19,
      name: 'Maryam',
      arabicName: 'مريم',
      meaning: 'Mary',
      totalAyahs: 98,
      revelation: 'Meccan',
      juzStart: 16),
  SurahMeta(
      number: 20,
      name: 'Ta-Ha',
      arabicName: 'طه',
      meaning: 'Ta-Ha',
      totalAyahs: 135,
      revelation: 'Meccan',
      juzStart: 16),
  SurahMeta(
      number: 21,
      name: 'Al-Anbiya',
      arabicName: 'الأنبياء',
      meaning: 'The Prophets',
      totalAyahs: 112,
      revelation: 'Meccan',
      juzStart: 17),
  SurahMeta(
      number: 22,
      name: 'Al-Hajj',
      arabicName: 'الحج',
      meaning: 'The Pilgrimage',
      totalAyahs: 78,
      revelation: 'Medinan',
      juzStart: 17),
  SurahMeta(
      number: 23,
      name: 'Al-Muminun',
      arabicName: 'المؤمنون',
      meaning: 'The Believers',
      totalAyahs: 118,
      revelation: 'Meccan',
      juzStart: 18),
  SurahMeta(
      number: 24,
      name: 'An-Nur',
      arabicName: 'النور',
      meaning: 'The Light',
      totalAyahs: 64,
      revelation: 'Medinan',
      juzStart: 18),
  SurahMeta(
      number: 25,
      name: 'Al-Furqan',
      arabicName: 'الفرقان',
      meaning: 'The Criterion',
      totalAyahs: 77,
      revelation: 'Meccan',
      juzStart: 18),
  SurahMeta(
      number: 26,
      name: 'Ash-Shuara',
      arabicName: 'الشعراء',
      meaning: 'The Poets',
      totalAyahs: 227,
      revelation: 'Meccan',
      juzStart: 19),
  SurahMeta(
      number: 27,
      name: 'An-Naml',
      arabicName: 'النمل',
      meaning: 'The Ant',
      totalAyahs: 93,
      revelation: 'Meccan',
      juzStart: 19),
  SurahMeta(
      number: 28,
      name: 'Al-Qasas',
      arabicName: 'القصص',
      meaning: 'The Stories',
      totalAyahs: 88,
      revelation: 'Meccan',
      juzStart: 20),
  SurahMeta(
      number: 29,
      name: 'Al-Ankabut',
      arabicName: 'العنكبوت',
      meaning: 'The Spider',
      totalAyahs: 69,
      revelation: 'Meccan',
      juzStart: 20),
  SurahMeta(
      number: 30,
      name: 'Ar-Rum',
      arabicName: 'الروم',
      meaning: 'The Romans',
      totalAyahs: 60,
      revelation: 'Meccan',
      juzStart: 21),
  SurahMeta(
      number: 31,
      name: 'Luqman',
      arabicName: 'لقمان',
      meaning: 'Luqman',
      totalAyahs: 34,
      revelation: 'Meccan',
      juzStart: 21),
  SurahMeta(
      number: 32,
      name: 'As-Sajdah',
      arabicName: 'السجدة',
      meaning: 'The Prostration',
      totalAyahs: 30,
      revelation: 'Meccan',
      juzStart: 21),
  SurahMeta(
      number: 33,
      name: 'Al-Ahzab',
      arabicName: 'الأحزاب',
      meaning: 'The Combined Forces',
      totalAyahs: 73,
      revelation: 'Medinan',
      juzStart: 21),
  SurahMeta(
      number: 34,
      name: 'Saba',
      arabicName: 'سبأ',
      meaning: 'Sheba',
      totalAyahs: 54,
      revelation: 'Meccan',
      juzStart: 22),
  SurahMeta(
      number: 35,
      name: 'Fatir',
      arabicName: 'فاطر',
      meaning: 'Originator',
      totalAyahs: 45,
      revelation: 'Meccan',
      juzStart: 22),
  SurahMeta(
      number: 36,
      name: 'Ya-Sin',
      arabicName: 'يس',
      meaning: 'Ya-Sin',
      totalAyahs: 83,
      revelation: 'Meccan',
      juzStart: 22),
  SurahMeta(
      number: 37,
      name: 'As-Saffat',
      arabicName: 'الصافات',
      meaning: 'Those in Ranks',
      totalAyahs: 182,
      revelation: 'Meccan',
      juzStart: 23),
  SurahMeta(
      number: 38,
      name: 'Sad',
      arabicName: 'ص',
      meaning: 'The Letter Sad',
      totalAyahs: 88,
      revelation: 'Meccan',
      juzStart: 23),
  SurahMeta(
      number: 39,
      name: 'Az-Zumar',
      arabicName: 'الزمر',
      meaning: 'The Troops',
      totalAyahs: 75,
      revelation: 'Meccan',
      juzStart: 23),
  SurahMeta(
      number: 40,
      name: 'Ghafir',
      arabicName: 'غافر',
      meaning: 'The Forgiver',
      totalAyahs: 85,
      revelation: 'Meccan',
      juzStart: 24),
  SurahMeta(
      number: 41,
      name: 'Fussilat',
      arabicName: 'فصلت',
      meaning: 'Explained in Detail',
      totalAyahs: 54,
      revelation: 'Meccan',
      juzStart: 24),
  SurahMeta(
      number: 42,
      name: 'Ash-Shuraa',
      arabicName: 'الشورى',
      meaning: 'The Consultation',
      totalAyahs: 53,
      revelation: 'Meccan',
      juzStart: 25),
  SurahMeta(
      number: 43,
      name: 'Az-Zukhruf',
      arabicName: 'الزخرف',
      meaning: 'Gold Adornments',
      totalAyahs: 89,
      revelation: 'Meccan',
      juzStart: 25),
  SurahMeta(
      number: 44,
      name: 'Ad-Dukhan',
      arabicName: 'الدخان',
      meaning: 'The Smoke',
      totalAyahs: 59,
      revelation: 'Meccan',
      juzStart: 25),
  SurahMeta(
      number: 45,
      name: 'Al-Jathiyah',
      arabicName: 'الجاثية',
      meaning: 'Crouching',
      totalAyahs: 37,
      revelation: 'Meccan',
      juzStart: 25),
  SurahMeta(
      number: 46,
      name: 'Al-Ahqaf',
      arabicName: 'الأحقاف',
      meaning: 'The Wind-Curved Sandhills',
      totalAyahs: 35,
      revelation: 'Meccan',
      juzStart: 26),
  SurahMeta(
      number: 47,
      name: 'Muhammad',
      arabicName: 'محمد',
      meaning: 'Muhammad',
      totalAyahs: 38,
      revelation: 'Medinan',
      juzStart: 26),
  SurahMeta(
      number: 48,
      name: 'Al-Fath',
      arabicName: 'الفتح',
      meaning: 'The Victory',
      totalAyahs: 29,
      revelation: 'Medinan',
      juzStart: 26),
  SurahMeta(
      number: 49,
      name: 'Al-Hujurat',
      arabicName: 'الحجرات',
      meaning: 'The Rooms',
      totalAyahs: 18,
      revelation: 'Medinan',
      juzStart: 26),
  SurahMeta(
      number: 50,
      name: 'Qaf',
      arabicName: 'ق',
      meaning: 'The Letter Qaf',
      totalAyahs: 45,
      revelation: 'Meccan',
      juzStart: 26),
  SurahMeta(
      number: 51,
      name: 'Adh-Dhariyat',
      arabicName: 'الذاريات',
      meaning: 'The Winnowing Winds',
      totalAyahs: 60,
      revelation: 'Meccan',
      juzStart: 26),
  SurahMeta(
      number: 52,
      name: 'At-Tur',
      arabicName: 'الطور',
      meaning: 'The Mount',
      totalAyahs: 49,
      revelation: 'Meccan',
      juzStart: 27),
  SurahMeta(
      number: 53,
      name: 'An-Najm',
      arabicName: 'النجم',
      meaning: 'The Star',
      totalAyahs: 62,
      revelation: 'Meccan',
      juzStart: 27),
  SurahMeta(
      number: 54,
      name: 'Al-Qamar',
      arabicName: 'القمر',
      meaning: 'The Moon',
      totalAyahs: 55,
      revelation: 'Meccan',
      juzStart: 27),
  SurahMeta(
      number: 55,
      name: 'Ar-Rahman',
      arabicName: 'الرحمن',
      meaning: 'The Most Merciful',
      totalAyahs: 78,
      revelation: 'Medinan',
      juzStart: 27),
  SurahMeta(
      number: 56,
      name: 'Al-Waqiah',
      arabicName: 'الواقعة',
      meaning: 'The Inevitable',
      totalAyahs: 96,
      revelation: 'Meccan',
      juzStart: 27),
  SurahMeta(
      number: 57,
      name: 'Al-Hadid',
      arabicName: 'الحديد',
      meaning: 'The Iron',
      totalAyahs: 29,
      revelation: 'Medinan',
      juzStart: 27),
  SurahMeta(
      number: 58,
      name: 'Al-Mujadila',
      arabicName: 'المجادلة',
      meaning: 'The Pleading Woman',
      totalAyahs: 22,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 59,
      name: 'Al-Hashr',
      arabicName: 'الحشر',
      meaning: 'The Exile',
      totalAyahs: 24,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 60,
      name: 'Al-Mumtahanah',
      arabicName: 'الممتحنة',
      meaning: 'She That is Examined',
      totalAyahs: 13,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 61,
      name: 'As-Saf',
      arabicName: 'الصف',
      meaning: 'The Ranks',
      totalAyahs: 14,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 62,
      name: 'Al-Jumuah',
      arabicName: 'الجمعة',
      meaning: 'The Congregation',
      totalAyahs: 11,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 63,
      name: 'Al-Munafiqun',
      arabicName: 'المنافقون',
      meaning: 'The Hypocrites',
      totalAyahs: 11,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 64,
      name: 'At-Taghabun',
      arabicName: 'التغابن',
      meaning: 'Mutual Disillusion',
      totalAyahs: 18,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 65,
      name: 'At-Talaq',
      arabicName: 'الطلاق',
      meaning: 'The Divorce',
      totalAyahs: 12,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 66,
      name: 'At-Tahrim',
      arabicName: 'التحريم',
      meaning: 'The Prohibition',
      totalAyahs: 12,
      revelation: 'Medinan',
      juzStart: 28),
  SurahMeta(
      number: 67,
      name: 'Al-Mulk',
      arabicName: 'الملك',
      meaning: 'The Sovereignty',
      totalAyahs: 30,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 68,
      name: 'Al-Qalam',
      arabicName: 'القلم',
      meaning: 'The Pen',
      totalAyahs: 52,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 69,
      name: 'Al-Haqqah',
      arabicName: 'الحاقة',
      meaning: 'The Inevitable Reality',
      totalAyahs: 52,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 70,
      name: 'Al-Maarij',
      arabicName: 'المعارج',
      meaning: 'The Ascending Stairways',
      totalAyahs: 44,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 71,
      name: 'Nuh',
      arabicName: 'نوح',
      meaning: 'Noah',
      totalAyahs: 28,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 72,
      name: 'Al-Jinn',
      arabicName: 'الجن',
      meaning: 'The Jinn',
      totalAyahs: 28,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 73,
      name: 'Al-Muzzammil',
      arabicName: 'المزمل',
      meaning: 'The Enshrouded One',
      totalAyahs: 20,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 74,
      name: 'Al-Muddaththir',
      arabicName: 'المدثر',
      meaning: 'The Cloaked One',
      totalAyahs: 56,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 75,
      name: 'Al-Qiyamah',
      arabicName: 'القيامة',
      meaning: 'The Resurrection',
      totalAyahs: 40,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 76,
      name: 'Al-Insan',
      arabicName: 'الإنسان',
      meaning: 'The Human Being',
      totalAyahs: 31,
      revelation: 'Medinan',
      juzStart: 29),
  SurahMeta(
      number: 77,
      name: 'Al-Mursalat',
      arabicName: 'المرسلات',
      meaning: 'The Emissaries',
      totalAyahs: 50,
      revelation: 'Meccan',
      juzStart: 29),
  SurahMeta(
      number: 78,
      name: 'An-Naba',
      arabicName: 'النبأ',
      meaning: 'The Announcement',
      totalAyahs: 40,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 79,
      name: 'An-Naziat',
      arabicName: 'النازعات',
      meaning: 'Those Who Drag Forth',
      totalAyahs: 46,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 80,
      name: 'Abasa',
      arabicName: 'عبس',
      meaning: 'He Frowned',
      totalAyahs: 42,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 81,
      name: 'At-Takwir',
      arabicName: 'التكوير',
      meaning: 'The Overthrowing',
      totalAyahs: 29,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 82,
      name: 'Al-Infitar',
      arabicName: 'الانفطار',
      meaning: 'The Cleaving',
      totalAyahs: 19,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 83,
      name: 'Al-Mutaffifin',
      arabicName: 'المطففين',
      meaning: 'Defrauding',
      totalAyahs: 36,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 84,
      name: 'Al-Inshiqaq',
      arabicName: 'الانشقاق',
      meaning: 'The Sundering',
      totalAyahs: 25,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 85,
      name: 'Al-Buruj',
      arabicName: 'البروج',
      meaning: 'Mansions of Stars',
      totalAyahs: 22,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 86,
      name: 'At-Tariq',
      arabicName: 'الطارق',
      meaning: 'The Morning Star',
      totalAyahs: 17,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 87,
      name: 'Al-Ala',
      arabicName: 'الأعلى',
      meaning: 'The Most High',
      totalAyahs: 19,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 88,
      name: 'Al-Ghashiyah',
      arabicName: 'الغاشية',
      meaning: 'The Overwhelming',
      totalAyahs: 26,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 89,
      name: 'Al-Fajr',
      arabicName: 'الفجر',
      meaning: 'The Dawn',
      totalAyahs: 30,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 90,
      name: 'Al-Balad',
      arabicName: 'البلد',
      meaning: 'The City',
      totalAyahs: 20,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 91,
      name: 'Ash-Shams',
      arabicName: 'الشمس',
      meaning: 'The Sun',
      totalAyahs: 15,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 92,
      name: 'Al-Layl',
      arabicName: 'الليل',
      meaning: 'The Night',
      totalAyahs: 21,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 93,
      name: 'Ad-Duha',
      arabicName: 'الضحى',
      meaning: 'The Morning Hours',
      totalAyahs: 11,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 94,
      name: 'Ash-Sharh',
      arabicName: 'الشرح',
      meaning: 'The Relief',
      totalAyahs: 8,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 95,
      name: 'At-Tin',
      arabicName: 'التين',
      meaning: 'The Fig',
      totalAyahs: 8,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 96,
      name: 'Al-Alaq',
      arabicName: 'العلق',
      meaning: 'The Clot',
      totalAyahs: 19,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 97,
      name: 'Al-Qadr',
      arabicName: 'القدر',
      meaning: 'The Power',
      totalAyahs: 5,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 98,
      name: 'Al-Bayyinah',
      arabicName: 'البينة',
      meaning: 'The Clear Proof',
      totalAyahs: 8,
      revelation: 'Medinan',
      juzStart: 30),
  SurahMeta(
      number: 99,
      name: 'Az-Zalzalah',
      arabicName: 'الزلزلة',
      meaning: 'The Earthquake',
      totalAyahs: 8,
      revelation: 'Medinan',
      juzStart: 30),
  SurahMeta(
      number: 100,
      name: 'Al-Adiyat',
      arabicName: 'العاديات',
      meaning: 'The Courser',
      totalAyahs: 11,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 101,
      name: 'Al-Qariah',
      arabicName: 'القارعة',
      meaning: 'The Calamity',
      totalAyahs: 11,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 102,
      name: 'At-Takathur',
      arabicName: 'التكاثر',
      meaning: 'The Rivalry',
      totalAyahs: 8,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 103,
      name: 'Al-Asr',
      arabicName: 'العصر',
      meaning: 'The Declining Day',
      totalAyahs: 3,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 104,
      name: 'Al-Humazah',
      arabicName: 'الهمزة',
      meaning: 'The Traducer',
      totalAyahs: 9,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 105,
      name: 'Al-Fil',
      arabicName: 'الفيل',
      meaning: 'The Elephant',
      totalAyahs: 5,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 106,
      name: 'Quraysh',
      arabicName: 'قريش',
      meaning: 'Quraysh',
      totalAyahs: 4,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 107,
      name: 'Al-Maun',
      arabicName: 'الماعون',
      meaning: 'Small Kindnesses',
      totalAyahs: 7,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 108,
      name: 'Al-Kawthar',
      arabicName: 'الكوثر',
      meaning: 'The Abundance',
      totalAyahs: 3,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 109,
      name: 'Al-Kafirun',
      arabicName: 'الكافرون',
      meaning: 'The Disbelievers',
      totalAyahs: 6,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 110,
      name: 'An-Nasr',
      arabicName: 'النصر',
      meaning: 'The Divine Support',
      totalAyahs: 3,
      revelation: 'Medinan',
      juzStart: 30),
  SurahMeta(
      number: 111,
      name: 'Al-Masad',
      arabicName: 'المسد',
      meaning: 'The Palm Fiber',
      totalAyahs: 5,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 112,
      name: 'Al-Ikhlas',
      arabicName: 'الإخلاص',
      meaning: 'The Sincerity',
      totalAyahs: 4,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 113,
      name: 'Al-Falaq',
      arabicName: 'الفلق',
      meaning: 'The Daybreak',
      totalAyahs: 5,
      revelation: 'Meccan',
      juzStart: 30),
  SurahMeta(
      number: 114,
      name: 'An-Nas',
      arabicName: 'الناس',
      meaning: 'Mankind',
      totalAyahs: 6,
      revelation: 'Meccan',
      juzStart: 30),
];

const List<JuzMeta> kJuzList = [
  JuzMeta(
      number: 1,
      arabicName: 'الم',
      startSurah: 'Al-Fatihah 1:1',
      startSurahNo: 1,
      startAyah: 1),
  JuzMeta(
      number: 2,
      arabicName: 'سَيَقُولُ',
      startSurah: 'Al-Baqarah 2:142',
      startSurahNo: 2,
      startAyah: 142),
  JuzMeta(
      number: 3,
      arabicName: 'تِلْكَ',
      startSurah: 'Al-Baqarah 2:253',
      startSurahNo: 2,
      startAyah: 253),
  JuzMeta(
      number: 4,
      arabicName: 'لَنْ تَنَالُوا',
      startSurah: 'Aal-E-Imran 3:92',
      startSurahNo: 3,
      startAyah: 92),
  JuzMeta(
      number: 5,
      arabicName: 'وَالْمُحْصَنَاتُ',
      startSurah: 'An-Nisa 4:24',
      startSurahNo: 4,
      startAyah: 24),
  JuzMeta(
      number: 6,
      arabicName: 'لَا يُحِبُّ',
      startSurah: 'An-Nisa 4:148',
      startSurahNo: 4,
      startAyah: 148),
  JuzMeta(
      number: 7,
      arabicName: 'وَإِذَا سَمِعُوا',
      startSurah: 'Al-Maidah 5:82',
      startSurahNo: 5,
      startAyah: 82),
  JuzMeta(
      number: 8,
      arabicName: 'وَلَوْ أَنَّنَا',
      startSurah: 'Al-Anam 6:111',
      startSurahNo: 6,
      startAyah: 111),
  JuzMeta(
      number: 9,
      arabicName: 'قَالَ الْمَلَأُ',
      startSurah: 'Al-Araf 7:87',
      startSurahNo: 7,
      startAyah: 87),
  JuzMeta(
      number: 10,
      arabicName: 'وَاعْلَمُوا',
      startSurah: 'Al-Anfal 8:41',
      startSurahNo: 8,
      startAyah: 41),
  JuzMeta(
      number: 11,
      arabicName: 'يَعْتَذِرُونَ',
      startSurah: 'At-Tawbah 9:93',
      startSurahNo: 9,
      startAyah: 93),
  JuzMeta(
      number: 12,
      arabicName: 'وَمَا مِنْ دَابَّةٍ',
      startSurah: 'Hud 11:6',
      startSurahNo: 11,
      startAyah: 6),
  JuzMeta(
      number: 13,
      arabicName: 'وَمَا أُبَرِّئُ',
      startSurah: 'Yusuf 12:53',
      startSurahNo: 12,
      startAyah: 53),
  JuzMeta(
      number: 14,
      arabicName: 'رُبَمَا',
      startSurah: 'Al-Hijr 15:1',
      startSurahNo: 15,
      startAyah: 1),
  JuzMeta(
      number: 15,
      arabicName: 'سُبْحَانَ',
      startSurah: 'Al-Isra 17:1',
      startSurahNo: 17,
      startAyah: 1),
  JuzMeta(
      number: 16,
      arabicName: 'قَالَ أَلَمْ',
      startSurah: 'Al-Kahf 18:75',
      startSurahNo: 18,
      startAyah: 75),
  JuzMeta(
      number: 17,
      arabicName: 'اقْتَرَبَ',
      startSurah: 'Al-Anbiya 21:1',
      startSurahNo: 21,
      startAyah: 1),
  JuzMeta(
      number: 18,
      arabicName: 'قَدْ أَفْلَحَ',
      startSurah: 'Al-Muminun 23:1',
      startSurahNo: 23,
      startAyah: 1),
  JuzMeta(
      number: 19,
      arabicName: 'وَقَالَ الَّذِينَ',
      startSurah: 'Al-Furqan 25:21',
      startSurahNo: 25,
      startAyah: 21),
  JuzMeta(
      number: 20,
      arabicName: 'أَمَّنْ خَلَقَ',
      startSurah: 'An-Naml 27:59',
      startSurahNo: 27,
      startAyah: 59),
  JuzMeta(
      number: 21,
      arabicName: 'اتْلُ مَا أُوحِيَ',
      startSurah: 'Al-Ankabut 29:45',
      startSurahNo: 29,
      startAyah: 45),
  JuzMeta(
      number: 22,
      arabicName: 'وَمَنْ يَقْنُتْ',
      startSurah: 'Al-Ahzab 33:31',
      startSurahNo: 33,
      startAyah: 31),
  JuzMeta(
      number: 23,
      arabicName: 'وَمَا لِيَ',
      startSurah: 'Ya-Sin 36:27',
      startSurahNo: 36,
      startAyah: 27),
  JuzMeta(
      number: 24,
      arabicName: 'فَمَنْ أَظْلَمُ',
      startSurah: 'Az-Zumar 39:32',
      startSurahNo: 39,
      startAyah: 32),
  JuzMeta(
      number: 25,
      arabicName: 'إِلَيْهِ يُرَدُّ',
      startSurah: 'Fussilat 41:47',
      startSurahNo: 41,
      startAyah: 47),
  JuzMeta(
      number: 26,
      arabicName: 'حم',
      startSurah: 'Al-Ahqaf 46:1',
      startSurahNo: 46,
      startAyah: 1),
  JuzMeta(
      number: 27,
      arabicName: 'قَالَ فَمَا',
      startSurah: 'Adh-Dhariyat 51:31',
      startSurahNo: 51,
      startAyah: 31),
  JuzMeta(
      number: 28,
      arabicName: 'قَدْ سَمِعَ',
      startSurah: 'Al-Mujadila 58:1',
      startSurahNo: 58,
      startAyah: 1),
  JuzMeta(
      number: 29,
      arabicName: 'تَبَارَكَ',
      startSurah: 'Al-Mulk 67:1',
      startSurahNo: 67,
      startAyah: 1),
  JuzMeta(
      number: 30,
      arabicName: 'عَمَّ',
      startSurah: 'An-Naba 78:1',
      startSurahNo: 78,
      startAyah: 1),
];

// ═══════════════════════════════════════════════════════
// MAIN SCREEN
// ═══════════════════════════════════════════════════════
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});
  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen>
    with TickerProviderStateMixin {
  late final TabController _tabCtrl;
  late final AnimationController _pulseCtrl, _shimCtrl;
  late final Animation<double> _pulse, _shim;

  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _lastSurahName;
  int _lastSurahNo = 0;
  int _lastPage = 1;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light));

    _tabCtrl = TabController(length: 2, vsync: this);

    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2400))
      ..repeat(reverse: true);
    _pulse = Tween<double>(begin: .3, end: 1.0)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));

    _shimCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat();
    _shim = Tween<double>(begin: -2.5, end: 2.5).animate(_shimCtrl);

    _searchCtrl.addListener(
        () => setState(() => _query = _searchCtrl.text.trim().toLowerCase()));
    _loadHive();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _pulseCtrl.dispose();
    _shimCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadHive() async {
    try {
      final box = await Hive.openBox('quran_prefs');
      final no = box.get('last_surah_no', defaultValue: 0) as int;
      if (no > 0 && mounted) {
        setState(() {
          _lastSurahNo = no;
          _lastSurahName =
              box.get('last_surah_name', defaultValue: '') as String;
          _lastPage = box.get('last_page', defaultValue: 1) as int;
        });
      }
    } catch (_) {}
  }

  List<SurahMeta> get _filteredSurahs {
    if (_query.isEmpty) return kSurahs;
    return kSurahs
        .where((s) =>
            s.name.toLowerCase().contains(_query) ||
            s.arabicName.contains(_query) ||
            s.meaning.toLowerCase().contains(_query) ||
            s.number.toString() == _query)
        .toList();
  }

  List<JuzMeta> get _filteredJuz {
    if (_query.isEmpty) return kJuzList;
    return kJuzList
        .where((j) =>
            j.number.toString() == _query ||
            j.startSurah.toLowerCase().contains(_query) ||
            j.arabicName.contains(_query) ||
            'para ${j.number}'.contains(_query) ||
            'juz ${j.number}'.contains(_query))
        .toList();
  }

  void _openSurah(SurahMeta s, {int startPage = 1}) {
    Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => QuranReaderScreen(surah: s, startPage: startPage),
        )).then((_) => _loadHive());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [_sliverHeader()],
        body: Column(children: [
          _tabBar(),
          _searchBar(),
          Expanded(
              child: TabBarView(
            controller: _tabCtrl,
            physics: const BouncingScrollPhysics(),
            children: [_surahTab(), _juzTab()],
          )),
        ]),
      ),
    );
  }

  // ── HEADER ────────────────────────────────────────────
  Widget _sliverHeader() => SliverAppBar(
        expandedHeight: 260,
        pinned: true,
        floating: false,
        backgroundColor: AppColors.darkBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarIconBrightness: Brightness.light),
        title: Row(children: [
          const Text('📖', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Al-Quran Al-Kareem',
                    style: TextStyles.bodyLargeDark
                        .copyWith(fontWeight: FontWeight.w800, fontSize: 14)),
                AnimatedBuilder(
                    animation: _shimCtrl,
                    builder: (_, __) => ShaderMask(
                          shaderCallback: (r) => LinearGradient(
                                  colors: const [
                                AppColors.goldDark,
                                AppColors.gold,
                                AppColors.goldLight,
                                AppColors.gold,
                                AppColors.goldDark
                              ],
                                  begin: Alignment(_shim.value - 1, 0),
                                  end: Alignment(_shim.value + 1, 0))
                              .createShader(r),
                          child: const Text('الْقُرْآنُ الْكَرِيمُ',
                              style: TextStyle(
                                  fontFamily: kFontArabic,
                                  fontSize: 13,
                                  color: Colors.white,
                                  height: 1.4)),
                        )),
              ]),
        ]),
        flexibleSpace: FlexibleSpaceBar(
          collapseMode: CollapseMode.parallax,
          background: _expandedHeader(),
        ),
      );

  Widget _expandedHeader() => Container(
        decoration: const BoxDecoration(
            gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.darkBgGold, AppColors.darkBg])),
        child: SafeArea(
            child: Column(children: [
          const SizedBox(height: 8),
          Expanded(child: _coverArea()),
          if (_lastSurahNo > 0) _resumeBanner(),
          const SizedBox(height: 8),
        ])),
      );

  Widget _coverArea() => Center(
          child: AnimatedBuilder(
        animation: _pulseCtrl,
        builder: (_, __) => Stack(alignment: Alignment.center, children: [
          Container(
              width: 155,
              height: 155,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [
                    AppColors.gold.withOpacity(.2 * _pulse.value),
                    Colors.transparent
                  ]))),
          Container(
            width: 110,
            height: 160,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                boxShadow: [
                  BoxShadow(
                      color: AppColors.gold.withOpacity(.4 * _pulse.value),
                      blurRadius: 24),
                  const BoxShadow(color: Colors.black87, blurRadius: 12)
                ]),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset('assets/images/quran_cover.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFF0F0A02),
                        child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('القرآن',
                                  style: TextStyle(
                                      fontFamily: kFontArabic,
                                      fontSize: 22,
                                      color: AppColors.gold)),
                              const Text('الكريم',
                                  style: TextStyle(
                                      fontFamily: kFontArabic,
                                      fontSize: 18,
                                      color: AppColors.goldLight)),
                              const SizedBox(height: 6),
                              Container(
                                  width: 45,
                                  height: .8,
                                  color: AppColors.goldMuted),
                              const SizedBox(height: 6),
                              Text('The Holy Quran',
                                  style: TextStyles.label.copyWith(
                                      fontSize: 7,
                                      color: AppColors.darkTextMuted)),
                            ])))),
          ),
        ]),
      ));

  Widget _resumeBanner() => GestureDetector(
        onTap: () {
          final s = kSurahs.firstWhere((x) => x.number == _lastSurahNo,
              orElse: () => kSurahs.first);
          _openSurah(s, startPage: _lastPage);
        },
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 0),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.darkBgGold,
              border: Border.all(
                  color: AppColors.gold.withOpacity(.45), width: 1.2)),
          child: Row(children: [
            Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.gold.withOpacity(.15),
                    border: Border.all(color: AppColors.gold.withOpacity(.4))),
                child: const Center(
                    child: Text('🔖', style: TextStyle(fontSize: 13)))),
            const SizedBox(width: 10),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Last Read',
                      style: TextStyle(
                          fontFamily: kFontUrdu,
                          color: AppColors.goldLight,
                          fontSize: 10,
                          height: 1.3)),
                  Text(_lastSurahName ?? '',
                      style: TextStyles.bodySmallDark.copyWith(
                          color: AppColors.darkTextPrimary,
                          fontWeight: FontWeight.w700)),
                ])),
            Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    gradient: const LinearGradient(
                        colors: [AppColors.goldDark, AppColors.gold])),
                child: const Text('Continue',
                    style: TextStyle(
                        fontFamily: kFontUrdu,
                        color: AppColors.darkBg,
                        fontSize: 10,
                        fontWeight: FontWeight.w700))),
          ]),
        ),
      );

  // ── TABS ──────────────────────────────────────────────
  Widget _tabBar() => Container(
        color: AppColors.darkBg,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Container(
          height: 46,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: AppColors.darkBgCard,
              border: Border.all(color: AppColors.darkBorder)),
          child: TabBar(
              controller: _tabCtrl,
              labelPadding: EdgeInsets.zero,
              indicator: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const LinearGradient(
                      colors: [AppColors.goldDark, AppColors.gold])),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: AppColors.darkBg,
              unselectedLabelColor: AppColors.darkTextMuted,
              labelStyle: TextStyles.buttonMedium,
              unselectedLabelStyle: TextStyles.bodySmallDark,
              tabs: const [Tab(text: '📖  Surah'), Tab(text: '📚  Para/Juz')]),
        ),
      );

  Widget _searchBar() => Container(
        color: AppColors.darkBg,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
        child: Container(
          height: 44,
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.darkBgCard,
              border: Border.all(color: AppColors.darkBorder)),
          child: Row(children: [
            const SizedBox(width: 12),
            const Icon(Icons.search_rounded,
                color: AppColors.darkTextMuted, size: 17),
            const SizedBox(width: 8),
            Expanded(
                child: TextField(
                    controller: _searchCtrl,
                    style: TextStyles.bodyMediumDark,
                    decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search for Surah name, number or meaning…',
                        hintStyle: TextStyles.bodySmallDark.copyWith(
                            color: AppColors.darkTextMuted, fontSize: 11)))),
            if (_query.isNotEmpty)
              GestureDetector(
                  onTap: () => _searchCtrl.clear(),
                  child: const Padding(
                      padding: EdgeInsets.all(10),
                      child: Icon(Icons.close_rounded,
                          color: AppColors.darkTextMuted, size: 15))),
          ]),
        ),
      );

  // ── SURAH TAB ─────────────────────────────────────────
  Widget _surahTab() {
    final surahs = _filteredSurahs;
    if (_query.isNotEmpty && surahs.isEmpty) return _emptyState();
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      itemCount: (_query.isEmpty ? 3 : 0) + surahs.length,
      itemBuilder: (_, i) {
        if (_query.isEmpty) {
          if (i == 0) {
            return _sectionBlock('چار قُل', '4 Qul', kFourQul, [
              AppColors.fajr,
              AppColors.gold,
              AppColors.asr,
              AppColors.isha
            ]);
          }
          if (i == 1) {
            return _sectionBlock('چھ کلمے', '6 Kalimas', kSixKalimas, [
              AppColors.asr,
              AppColors.fajr,
              AppColors.isha,
              AppColors.maghrib,
              AppColors.gold,
              AppColors.asr
            ]);
          }
          if (i == 2) return _duroodBlock();
          return _surahCard(surahs[i - 3], i - 3);
        }
        return _surahCard(surahs[i], i);
      },
    );
  }

  // ── 4 QUL / 6 KALIMA SECTION ─────────────────────────
  Widget _sectionBlock(String titleUr, String titleEn, List<IslamicItem> items,
      List<Color> colors) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, top: 6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionHdr(titleUr, titleEn),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.0),
          itemBuilder: (_, i) =>
              _specialCard(items[i], colors[i % colors.length], i),
        ),
      ]),
    );
  }

  Widget _specialCard(IslamicItem item, Color c, int i) => GestureDetector(
        onTap: () => _showIslamicSheet(item, c),
        child: AnimatedBuilder(
          animation: _pulseCtrl,
          builder: (_, __) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    colors: [
                      c.withOpacity(.22),
                      AppColors.darkBgCard,
                      c.withOpacity(.08)
                    ]),
                border: Border.all(color: c.withOpacity(.45), width: 1.1),
                boxShadow: [
                  BoxShadow(
                      color: c.withOpacity(.15 * _pulse.value),
                      blurRadius: 14,
                      offset: const Offset(0, 4)),
                  const BoxShadow(color: Colors.black87, blurRadius: 6)
                ]),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(item.titleAr,
                      style: TextStyle(
                          fontFamily: kFontArabic,
                          fontSize: 15,
                          color: c,
                          height: 1.3),
                      textDirection: TextDirection.rtl),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: c.withOpacity(.12)),
                            child: Icon(Icons.arrow_upward_rounded,
                                size: 12, color: c)),
                        Expanded(
                            child: Text(item.title,
                                textAlign: TextAlign.right,
                                style: TextStyles.label.copyWith(
                                    color: AppColors.darkTextSecondary,
                                    fontSize: 8),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis)),
                      ]),
                ]),
          ),
        ),
      );

  // ── DUROOD SECTION ────────────────────────────────────
  Widget _duroodBlock() => Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _sectionHdr('درود شریف', 'Durood Shareef'),
          const SizedBox(height: 10),
          SizedBox(
            height: 105,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: kDurood.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                const colors = [
                  AppColors.maghrib,
                  AppColors.isha,
                  AppColors.gold,
                  AppColors.fajr,
                  AppColors.asr
                ];
                final c = colors[i % colors.length];
                return GestureDetector(
                  onTap: () => _showIslamicSheet(kDurood[i], c),
                  child: AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, __) => Container(
                      width: 168,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                              begin: const Alignment(-1, -.8),
                              end: const Alignment(1, .8),
                              colors: [
                                c.withOpacity(.2),
                                AppColors.darkBgCard,
                                c.withOpacity(.06)
                              ]),
                          border: Border.all(color: c.withOpacity(.4)),
                          boxShadow: [
                            BoxShadow(
                                color: c.withOpacity(.12 * _pulse.value),
                                blurRadius: 14),
                            const BoxShadow(color: Colors.black, blurRadius: 6)
                          ]),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('🌹',
                                      style: TextStyle(fontSize: 16)),
                                  Text(kDurood[i].titleAr,
                                      style: TextStyle(
                                          fontFamily: kFontArabic,
                                          fontSize: 13,
                                          color: c,
                                          height: 1.3)),
                                ]),
                            const SizedBox(height: 6),
                            Text(kDurood[i].title,
                                style: TextStyles.label.copyWith(
                                    color: AppColors.darkTextSecondary,
                                    fontSize: 9),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.right),
                          ]),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          // Divider before surah list
          Row(children: [
            Expanded(
                child: Container(
                    height: .7,
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [
                      Colors.transparent,
                      AppColors.darkBorderGold
                    ])))),
            const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('سُوَرُ الْقُرْآنِ',
                    style: TextStyle(
                        fontFamily: kFontArabic,
                        fontSize: 13,
                        color: AppColors.goldMuted))),
            Expanded(
                child: Container(
                    height: .7,
                    decoration: const BoxDecoration(
                        gradient: LinearGradient(colors: [
                      AppColors.darkBorderGold,
                      Colors.transparent
                    ])))),
          ]),
          const SizedBox(height: 14),
        ]),
      );

  // ── SURAH CARD ────────────────────────────────────────
  Widget _surahCard(SurahMeta s, int idx) {
    final isMeccan = s.revelation == 'Meccan';
    final c = isMeccan ? AppColors.fajr : AppColors.asr;
    return GestureDetector(
      onTap: () => _openSurah(s),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.darkBgCard,
            border: Border.all(color: AppColors.darkBorder)),
        child: Row(children: [
          // Number circle
          Container(
            width: 52,
            height: 52,
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                    begin: const Alignment(-.7, -.9),
                    end: const Alignment(.7, .9),
                    colors: [
                      c.withOpacity(.25),
                      AppColors.darkBgCard,
                      c.withOpacity(.1)
                    ]),
                border: Border.all(color: c.withOpacity(.5), width: 1.2)),
            child: Center(
                child: Text('${s.number}',
                    style: TextStyle(
                        color: c,
                        fontSize: s.number > 99 ? 11 : 13,
                        fontWeight: FontWeight.w900,
                        fontFamily: 'Poppins'))),
          ),
          // Info
          Expanded(
              child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(s.name,
                    style: TextStyles.bodyLargeDark
                        .copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
                Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(s.arabicName,
                        style: const TextStyle(
                            fontFamily: kFontArabic,
                            fontSize: 18,
                            color: AppColors.gold,
                            height: 1.3))),
              ]),
              const SizedBox(height: 3),
              Row(children: [
                _chip(isMeccan ? 'مکی' : 'مدنی', c),
                const SizedBox(width: 5),
                _chip('${s.totalAyahs} آیات', AppColors.darkTextMuted),
                const SizedBox(width: 5),
                _chip('Juz ${s.juzStart}', AppColors.goldDark),
                const Spacer(),
                Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(s.meaning,
                        style: TextStyles.bodySmallDark.copyWith(
                            fontSize: 9, color: AppColors.darkTextMuted))),
              ]),
            ]),
          )),
        ]),
      ),
    );
  }

  // ── JUZ TAB ───────────────────────────────────────────
  Widget _juzTab() {
    final list = _filteredJuz;
    if (list.isEmpty) return _emptyState();
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: list.length,
      itemBuilder: (_, i) => _juzCard(list[i]),
    );
  }

  Widget _juzCard(JuzMeta j) {
    return GestureDetector(
      onTap: () {
        // Find surah for this Juz and open it
        final s = kSurahs.firstWhere((x) => x.number == j.startSurahNo,
            orElse: () => kSurahs.first);
        _openSurah(s);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: AppColors.darkBgCard,
            border: Border.all(color: AppColors.darkBorderGold)),
        child: Row(children: [
          // Para number badge
          Container(
            width: 58,
            height: 58,
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                    begin: Alignment(-.7, -.9),
                    end: Alignment(.7, .9),
                    colors: [
                      Color(0xFF252010),
                      Color(0xFF111111),
                      Color(0xFF0D0900)
                    ]),
                border: Border.all(
                    color: AppColors.gold.withOpacity(.5), width: 1.5)),
            child: Center(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                  Text('${j.number}',
                      style: TextStyles.goldText
                          .copyWith(fontSize: 18, fontWeight: FontWeight.w900)),
                ])),
          ),
          // Info
          Expanded(
              child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Para ${j.number}',
                    style: TextStyles.bodyLargeDark
                        .copyWith(fontWeight: FontWeight.w700, fontSize: 14)),
                Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(j.arabicName,
                        style: const TextStyle(
                            fontFamily: kFontArabic,
                            fontSize: 20,
                            color: AppColors.goldLight,
                            height: 1.3))),
              ]),
              const SizedBox(height: 3),
              Text(j.startSurah,
                  style: TextStyles.bodySmallDark
                      .copyWith(fontSize: 10, color: AppColors.darkTextMuted)),
            ]),
          )),
        ]),
      ),
    );
  }

  // ── ISLAMIC BOTTOM SHEET ──────────────────────────────
  void _showIslamicSheet(IslamicItem item, Color c) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: .85,
        minChildSize: .4,
        maxChildSize: .97,
        builder: (_, ctrl) => Container(
          decoration: BoxDecoration(
              color: AppColors.darkBgCard,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(26)),
              border:
                  Border(top: BorderSide(color: c.withOpacity(.6), width: 2))),
          child: Column(children: [
            // Drag handle
            Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(2),
                        color: AppColors.darkBorder))),
            // Title bar
            Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: Row(children: [
                  Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: c.withOpacity(.15),
                          border: Border.all(color: c.withOpacity(.4))),
                      child: Text(item.titleAr,
                          style: TextStyle(
                              fontFamily: kFontArabic,
                              fontSize: 13,
                              color: c,
                              height: 1.3))),
                  const SizedBox(width: 10),
                  Expanded(
                      child: Text(item.title,
                          style: TextStyles.bodyMediumDark
                              .copyWith(fontWeight: FontWeight.w700))),
                  GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.darkBgCardUp,
                              border: Border.all(color: AppColors.darkBorder)),
                          child: const Icon(Icons.close_rounded,
                              size: 16, color: AppColors.darkTextMuted))),
                ])),
            const Divider(
                height: 20,
                color: AppColors.darkBorder,
                indent: 20,
                endIndent: 20),
            // Scrollable content
            Expanded(
                child: ListView(
              controller: ctrl,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
              children: [
                // Arabic text box
                Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: AppColors.darkBgGold,
                        border: Border.all(
                            color: AppColors.gold.withOpacity(.5), width: 1.3),
                        boxShadow: [
                          BoxShadow(
                              color: AppColors.gold.withOpacity(.12),
                              blurRadius: 20)
                        ]),
                    child: Stack(children: [
                      const Positioned(
                          top: 0,
                          left: 0,
                          child: CustomPaint(
                              painter: _Corner(flip: false),
                              size: Size(24, 24))),
                      const Positioned(
                          top: 0,
                          right: 0,
                          child: CustomPaint(
                              painter: _Corner(flip: true),
                              size: Size(24, 24))),
                      Positioned(
                          bottom: 0,
                          left: 0,
                          child: Transform.flip(
                              flipY: true,
                              child: const CustomPaint(
                                  painter: _Corner(flip: false),
                                  size: Size(24, 24)))),
                      Positioned(
                          bottom: 0,
                          right: 0,
                          child: Transform.flip(
                              flipX: true,
                              flipY: true,
                              child: const CustomPaint(
                                  painter: _Corner(flip: true),
                                  size: Size(24, 24)))),
                      Padding(
                          padding: const EdgeInsets.all(10),
                          child: Text(item.arabic,
                              style: const TextStyle(
                                  fontFamily: kFontArabic,
                                  fontSize: 22,
                                  color: AppColors.gold,
                                  height: 2.0,
                                  letterSpacing: .2),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl)),
                    ])),
                const SizedBox(height: 16),
                // Urdu translation
                if (item.urdu.isNotEmpty)
                  _transBox('اردو ترجمہ', item.urdu, c, true),
                // English translation
                if (item.english.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _transBox('English Translation', item.english, c, false),
                ],
                const SizedBox(height: 24),
                // Close button
                GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                        height: 50,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            gradient: LinearGradient(
                                colors: [AppColors.goldDark, c])),
                        child: const Center(
                            child: Text('Close',
                                style: TextStyle(
                                    fontFamily: kFontUrdu,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15))))),
              ],
            )),
          ]),
        ),
      ),
    );
  }

  Widget _transBox(String lbl, String text, Color c, bool isUrdu) => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: AppColors.darkBgCardUp,
          border: Border(
              left: BorderSide(
                  color: isUrdu ? c : AppColors.darkBorder, width: 3),
              right: const BorderSide(color: AppColors.darkBorder),
              top: const BorderSide(color: AppColors.darkBorder),
              bottom: const BorderSide(color: AppColors.darkBorder))),
      child: Column(
          crossAxisAlignment:
              isUrdu ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            Text(lbl,
                style: TextStyles.label.copyWith(
                    color: AppColors.goldLight,
                    fontSize: 9,
                    letterSpacing: 1.5)),
            const SizedBox(height: 8),
            Text(text,
                style: isUrdu
                    ? const TextStyle(
                        fontFamily: kFontUrdu,
                        fontSize: 16,
                        color: AppColors.darkTextPrimary,
                        height: 1.9)
                    : TextStyles.bodySmallDark
                        .copyWith(fontStyle: FontStyle.italic, height: 1.6),
                textAlign: isUrdu ? TextAlign.right : TextAlign.left,
                textDirection: isUrdu ? TextDirection.rtl : TextDirection.ltr),
          ]));

  // ── HELPERS ───────────────────────────────────────────
  Widget _emptyState() => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('ابْحَثْ',
            style: TextStyle(
                fontFamily: kFontArabic,
                fontSize: 52,
                color: AppColors.darkBorderGold)),
        const SizedBox(height: 12),
        Text('کوئی نتیجہ نہیں ملا "$_query"',
            style: TextStyles.bodyMediumDark
                .copyWith(color: AppColors.darkTextMuted)),
      ]));

  Widget _sectionHdr(String urdu, [String en = '']) => Row(children: [
        Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
                gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [AppColors.goldLight, AppColors.gold]),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(urdu,
            style: const TextStyle(
                fontFamily: kFontUrdu,
                fontSize: 15,
                color: Colors.white,
                fontWeight: FontWeight.w700,
                height: 1.3)),
        if (en.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text('· $en', style: TextStyles.bodySmallDark.copyWith(fontSize: 11)),
        ],
      ]);

  Widget _chip(String t, Color c) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          color: c.withOpacity(.1),
          border: Border.all(color: c.withOpacity(.25))),
      child: Text(t, style: TextStyles.label.copyWith(color: c, fontSize: 8)));
}

// PAINTERS ─────────────────────────────────────────────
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
