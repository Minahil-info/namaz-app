// ═══════════════════════════════════════════════════════════════════════════
// quran_model.dart — Deen Connect Quran Data Models
//
// YEH FILE KYA HAI:
//   Quran ke liye clean data models. Yeh models in screens mein use hote hain:
//     - quran_reader_screen.dart  → AyahData (wahan defined)
//     - quran_database.dart       → QuranDatabase.search() returns AyahData
//     - global_search_screen.dart → AyahData display
//
// MODEL CONFUSION FIX:
//   Pehle 2 alag model files thin:
//     quran_model.dart  → SurahModel, AyahModel (unused duplicates)
//     surah_model.dart  → Surah, Ayah, Bookmark
//     quran_reader_screen.dart → AyahData (actually used)
//
//   Ab yeh file in sab ko properly document karti hai aur
//   global_search_screen ke liye SearchResultAyah model define karti hai.
//
// ACTUAL DATA FLOW:
//   QuranDataService.getSurah(no) → List<AyahData>
//   QuranDatabase.search(q)       → List<AyahData>
//   Global search displays        → AyahData (surahNumber, ayahNumber se)
// ═══════════════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
// SURAH META MODEL
// quran_screen.dart mein SurahMeta use hoti hai — woh wahan defined hai.
// Yeh yahan reference ke liye documentation hai.
// ─────────────────────────────────────────────────────────────────────────────
//
// quran_screen.dart mein:
// class SurahMeta {
//   final int number, totalAyahs, juzStart;
//   final String name, arabicName, meaning, revelation;
// }
//

// ─────────────────────────────────────────────────────────────────────────────
// AYAH MODEL — Global search aur display ke liye
// quran_reader_screen.dart ka AyahData base model hai,
// lekin search results display ke liye yeh extended version use karo.
// ─────────────────────────────────────────────────────────────────────────────

/// SearchResultAyah — Global search screen ke liye display model
///
/// AyahData se alag hai kyunke isme surah name bhi hota hai
/// jo display ke liye chahiye.
///
/// Usage (global_search_screen.dart mein):
/// ```dart
/// child: Text(
///   'Surah ${result.surahName} ${result.surahNumber}:${result.ayahNumber}',
///   style: TextStyle(color: AppColors.isha),
/// ),
/// ```
class SearchResultAyah {
  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String surahArabicName;
  final String arabicText;
  final String urduText;
  final String englishText;

  const SearchResultAyah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    required this.surahArabicName,
    required this.arabicText,
    required this.urduText,
    required this.englishText,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// LEGACY MODELS — Pehle ki files se compatibility ke liye
// Ye models abhi direct use nahi ho rahe lekin agar kisi
// doosri jagah reference ho to yahan se import karo.
// ─────────────────────────────────────────────────────────────────────────────

/// AyahModel — JSON se parse karne ke liye (legacy)
/// Ab QuranDataService direct AyahData create karta hai.
/// Sirf tab use karo jab custom JSON format parse karna ho.
class AyahModel {
  final int number;
  final String textArabic;
  final String textUrdu;

  const AyahModel({
    required this.number,
    required this.textArabic,
    required this.textUrdu,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json) {
    return AyahModel(
      number: (json['verse'] ?? json['id'] ?? 0) as int,
      textArabic: (json['text'] ?? json['ar'] ?? '') as String,
      textUrdu: (json['translation'] ?? json['ur'] ?? '') as String,
    );
  }

  Map<String, dynamic> toJson() => {
        'verse': number,
        'text': textArabic,
        'translation': textUrdu,
      };
}

/// SurahModel — Complete surah with ayahs (legacy)
class SurahModel {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final List<AyahModel> ayahs;

  const SurahModel({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.ayahs,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// TAJWEED PARSER — Display ke liye (placeholder)
// ─────────────────────────────────────────────────────────────────────────────

/// TajweedParser — Arabic text ko colored spans mein parse karo
///
/// Abhi simple implementation — baad mein RegEx se tajweed rules add kar sakte ho.
class TajweedParser {
  TajweedParser._();

  static List<TextSpan> parseTajweed(String text, {double fontSize = 26}) {
    // TODO: Add tajweed coloring rules with RegEx
    // Jaise: Ghunnah, Idgham, Qalqalah rules
    return [
      TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'AlMajeed',
          fontSize: fontSize,
          color: Colors.black,
          height: 2.0,
        ),
      ),
    ];
  }
}
