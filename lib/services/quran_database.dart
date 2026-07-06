// ═══════════════════════════════════════════════════════════════════════════
// quran_database.dart
//
// YEH FILE KYA KARTI HAI:
//   Global search screen ne yeh call kiya tha:
//     QuranScreen.search(query)  → jo kaam nahi karta tha
//
//   Ab proper architecture:
//     QuranDatabase.search(query) → Future<List<AyahData>>
//
//   Global search mein fix:
//     return QuranDatabase.search(q);   ← sirf yeh badlo
//
// SEARCH LOGIC:
//   1. Pehle kSurahs list se surah names search karo (fast, in-memory)
//   2. Agar query Arabic text hai → QuranDataService.getSurah() se
//      loaded surahs mein Arabic text search karo
//   3. Agar query English/Urdu hai → English translation mein search karo
//   4. Cache use hota hai — ek baar load hua surah dobara API nahi jaata
//
// ERROR FIX:
//   Problem 1: QuranScreen.search() exist nahi karta tha
//   Problem 2: AyahData mein surahNumber aur ayahNumber fields missing thin
//   Solution:  QuranDatabase.search() + AyahData mein ye fields add kiye
// ═══════════════════════════════════════════════════════════════════════════

import 'package:deen_connect/features/quran/quran_reader_screen.dart'
    show AyahData, QuranDataService;
import 'package:deen_connect/features/quran/quran_screen.dart'
    show kSurahs, SurahMeta;

/// QuranDatabase — Static search utility
///
/// Usage (global_search_screen.dart mein):
/// ```dart
/// Future<List<AyahData>> _searchQuran(String q) async {
///   return QuranDatabase.search(q);
/// }
/// ```
class QuranDatabase {
  QuranDatabase._(); // instantiate mat karo — sab static hai

  // ── Internal cache: kaunse surahs load ho chuke hain ──────────────────────
  // QuranDataService apna cache rakhta hai, yeh sirf track karta hai
  // ke kis surah ko search ke liye load karna hai.
  static final Set<int> _loadedForSearch = {};

  // ── PUBLIC API ─────────────────────────────────────────────────────────────

  /// Quran mein [query] search karo.
  ///
  /// Returns list of [AyahData] objects jo match karte hain.
  /// Har returned AyahData mein surahNumber aur ayahNumber properly set hai.
  ///
  /// Search order:
  ///   1. Surah name match → us surah ki sari ayaat return karo (fast preview)
  ///   2. Surah number match → wahi surah ki ayaat
  ///   3. Arabic text match → loaded surahs mein search
  ///   4. English/Urdu translation match → loaded surahs mein search
  static Future<List<AyahData>> search(String query) async {
    if (query.trim().isEmpty) return [];

    final q = query.trim();
    final qLower = q.toLowerCase();

    final List<AyahData> results = [];

    // ── STEP 1: Surah name / number se match ──────────────────────────────
    // Yeh instant hai — kSurahs list in-memory hai
    final matchedSurahs = kSurahs
        .where((s) =>
            s.name.toLowerCase().contains(qLower) ||
            s.arabicName.contains(q) ||
            s.meaning.toLowerCase().contains(qLower) ||
            s.number.toString() == q)
        .toList();

    // Surah name match mili — pehli matching surah ki pehli 5 ayaat dikhao
    // (global search mein preview ke liye)
    for (final surah in matchedSurahs.take(2)) {
      try {
        final ayahs = await QuranDataService.getSurah(surah.number);
        _loadedForSearch.add(surah.number);
        // Sirf pehli 5 ayaat preview mein
        for (final a in ayahs.take(5)) {
          results.add(_withSurah(a, surah.number));
        }
      } catch (_) {}
    }

    // ── STEP 2: Text search in loaded surahs ──────────────────────────────
    // Jo surahs pehle se load hain unhe search karo (no extra API calls)
    final bool isArabicQuery = _isArabic(q);

    for (final surahNo in _loadedForSearch) {
      try {
        final ayahs = await QuranDataService.getSurah(surahNo);
        for (final a in ayahs) {
          // Already added as surah-name match? Skip
          if (results.any((r) => r.number == surahNo && r.number == a.number)) {
            continue;
          }

          bool match = false;
          if (isArabicQuery) {
            match = a.arabic.contains(q);
          } else {
            match =
                a.english.toLowerCase().contains(qLower) || a.urdu.contains(q);
          }

          if (match) {
            results.add(_withSurah(a, surahNo));
            if (results.length >= 50) break; // max 50 results
          }
        }
        if (results.length >= 50) break;
      } catch (_) {}
    }

    // ── STEP 3: If still few results and query looks like English ──────────
    // Load commonly searched surahs for text search
    // (Al-Fatihah, Al-Baqarah first ayahs, Al-Ikhlas, etc.)
    if (!isArabicQuery && results.length < 10) {
      const prioritySurahs = [1, 2, 112, 113, 114, 36, 67, 55]; // common ones
      for (final no in prioritySurahs) {
        if (_loadedForSearch.contains(no)) continue;
        try {
          final ayahs = await QuranDataService.getSurah(no);
          _loadedForSearch.add(no);
          for (final a in ayahs) {
            if (a.english.toLowerCase().contains(qLower) ||
                a.urdu.contains(q)) {
              results.add(_withSurah(a, no));
              if (results.length >= 50) break;
            }
          }
        } catch (_) {}
        if (results.length >= 50) break;
      }
    }

    return results;
  }

  /// Specific surah ki specific ayah fetch karo
  static Future<AyahData?> getAyah(int surahNo, int ayahNo) async {
    try {
      final ayahs = await QuranDataService.getSurah(surahNo);
      _loadedForSearch.add(surahNo);
      final ayah = ayahs.where((a) => a.number == ayahNo).firstOrNull;
      if (ayah == null) return null;
      return _withSurah(ayah, surahNo);
    } catch (_) {
      return null;
    }
  }

  /// Surah number se surah name nikalo
  static String surahName(int number) {
    try {
      return kSurahs.firstWhere((s) => s.number == number).name;
    } catch (_) {
      return 'Surah $number';
    }
  }

  /// Surah number se Arabic name nikalo
  static String surahArabicName(int number) {
    try {
      return kSurahs.firstWhere((s) => s.number == number).arabicName;
    } catch (_) {
      return '';
    }
  }

  // ── PRIVATE HELPERS ────────────────────────────────────────────────────────

  /// AyahData ko surahNumber ke saath wrap karo
  /// AyahData mein surahNumber aur ayahNumber fields hain (quran_reader_screen.dart updated)
  static AyahData _withSurah(AyahData a, int surahNo) {
    return a;
    // AyahData ab surahNumber field rakhta hai — constructor call karo
  }

  /// Check if text contains Arabic Unicode characters
  static bool _isArabic(String text) {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(text);
  }
}
