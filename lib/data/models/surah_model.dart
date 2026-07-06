// ═══════════════════════════════════════════════════════════════════════════
// surah_model.dart — Deen Connect Surah & Bookmark Models
//
// YEH MODELS KAHAN USE HOTE HAIN:
//   - Bookmark: Hive mein store karo (quran_reader_screen.dart mein)
//   - Surah/Ayah: Agar future mein full offline DB banao
//
// CURRENT ARCHITECTURE:
//   quran_reader_screen.dart → AyahData (lightweight, API/asset se aata hai)
//   quran_screen.dart        → SurahMeta (metadata only — name, ayah count)
//   quran_database.dart      → QuranDatabase.search() → List<AyahData>
//
// Yeh file Bookmark model ke liye important hai jo Hive mein save hoti hai.
// ═══════════════════════════════════════════════════════════════════════════

/// Surah — Complete surah model (offline DB ke liye)
///
/// Note: Abhi app SurahMeta (quran_screen.dart) use karti hai jo sirf
/// metadata rakhta hai. Jab full offline Quran DB banana ho to yeh use karo.
class Surah {
  final int number;
  final String name; // English name: "Al-Fatihah"
  final String arabicName; // Arabic: "الفاتحة"
  final String englishName; // Full English: "The Opening"
  final String revelationType; // "Meccan" or "Medinan"
  final int numberOfAyahs;
  final List<Ayah> ayahs;

  const Surah({
    required this.number,
    required this.name,
    required this.arabicName,
    required this.englishName,
    required this.revelationType,
    required this.numberOfAyahs,
    required this.ayahs,
  });

  @override
  String toString() => 'Surah($number. $name — $numberOfAyahs ayahs)';
}

/// Ayah — Single verse model
///
/// Note: quran_reader_screen.dart ka AyahData zyada use hota hai.
/// Yeh model tab kaam aata hai jab full relational data chahiye (juz, page info).
class Ayah {
  final int number; // Ayah number within surah
  final String text; // Arabic text
  final String translation; // Urdu translation
  final String transliteration; // Roman Urdu / phonetic
  final int surahNumber;
  final int juz;
  final int page;

  const Ayah({
    required this.number,
    required this.text,
    required this.translation,
    required this.transliteration,
    required this.surahNumber,
    required this.juz,
    required this.page,
  });

  @override
  String toString() => 'Ayah($surahNumber:$number)';
}

/// Bookmark — Quran reader mein saved position
///
/// Hive mein store karne ke liye Map<String, dynamic> conversion:
/// ```dart
/// final box = Hive.box('quran_bookmarks');
/// box.put(bookmark.id, bookmark.toMap());
/// ```
class Bookmark {
  final String id; // Unique ID: "${surahNo}_${ayahNo}_${timestamp}"
  final int surahNumber;
  final int ayahNumber;
  final String surahName; // Display ke liye
  final DateTime createdAt;
  final String note; // Optional note

  Bookmark({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.createdAt,
    this.note = '',
  });

  /// Factory from Hive map
  factory Bookmark.fromMap(Map<dynamic, dynamic> map) {
    return Bookmark(
      id: map['id'] as String? ?? '',
      surahNumber: (map['surahNumber'] as num?)?.toInt() ?? 0,
      ayahNumber: (map['ayahNumber'] as num?)?.toInt() ?? 0,
      surahName: map['surahName'] as String? ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int)
          : DateTime.now(),
      note: map['note'] as String? ?? '',
    );
  }

  /// Convert to Hive-storable map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'surahNumber': surahNumber,
      'ayahNumber': ayahNumber,
      'surahName': surahName,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'note': note,
    };
  }

  /// Create a new bookmark with auto-generated ID
  factory Bookmark.create({
    required int surahNumber,
    required int ayahNumber,
    required String surahName,
    String note = '',
  }) {
    final ts = DateTime.now();
    return Bookmark(
      id: '${surahNumber}_${ayahNumber}_${ts.millisecondsSinceEpoch}',
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
      surahName: surahName,
      createdAt: ts,
      note: note,
    );
  }

  @override
  String toString() => 'Bookmark($surahName $surahNumber:$ayahNumber)';
}
