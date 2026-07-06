// ═══════════════════════════════════════════════════════════════════
// lib/services/hadith_service.dart
// ═══════════════════════════════════════════════════════════════════
//
// TWO-LAYER FALLBACK SYSTEM:
//   Primary  → https://hadith.api.greentechapps.com  (paginated, fast)
//   Fallback → https://api.hadith.gading.dev          (range-based)
//
// No API key required. Both are free and public.
//
// USAGE:
//   final svc = HadithService();
//   final page = await svc.fetchPage(bookId: 'bukhari', page: 1);
//   final results = await svc.search('patience');
// ═══════════════════════════════════════════════════════════════════

import 'dart:convert';
import 'package:http/http.dart' as http;

// ─── Hadith model ──────────────────────────────────────────────────

class Hadith {
  final int id;
  final String bookId;
  final String bookName;
  final String hadithNumber;
  final String textArabic;
  final String textUrdu;
  final String textEnglish;
  final String chapter;

  const Hadith({
    required this.id,
    required this.bookId,
    required this.bookName,
    required this.hadithNumber,
    required this.textArabic,
    required this.textUrdu,
    required this.textEnglish,
    required this.chapter,
  });

  // ── Primary API shape ──────────────────────────────────────────
  factory Hadith.fromPrimary(
      Map<String, dynamic> j, String bookId, String bookName) {
    return Hadith(
      id: j['id'] as int? ?? 0,
      bookId: bookId,
      bookName: bookName,
      hadithNumber: (j['hadithNumber'] ?? j['id'] ?? '').toString(),
      textArabic: _strip(j['hadith']?['ara'] ?? j['arabic'] ?? ''),
      textUrdu: _strip(j['hadith']?['urd'] ?? j['urdu'] ?? ''),
      textEnglish: _strip(j['hadith']?['eng'] ?? j['english'] ?? ''),
      chapter: _strip(j['chapter']?['eng'] ?? j['chapterName'] ?? ''),
    );
  }

  // ── Fallback API shape ─────────────────────────────────────────
  factory Hadith.fromFallback(
      Map<String, dynamic> j, String bookId, String bookName) {
    return Hadith(
      id: j['number'] as int? ?? 0,
      bookId: bookId,
      bookName: bookName,
      hadithNumber: (j['number'] ?? '').toString(),
      textArabic: _strip(j['arab'] ?? ''),
      textUrdu: '',
      textEnglish: _strip(j['id'] ?? j['en']?['text'] ?? ''),
      chapter: _strip(j['chapterName'] ?? ''),
    );
  }

  // Strip HTML tags that some APIs include in text
  static String _strip(dynamic val) =>
      (val ?? '').toString().replaceAll(RegExp(r'<[^>]*>'), '').trim();
}

// ─── Page result wrapper ───────────────────────────────────────────

class HadithPageResult {
  final List<Hadith> hadiths;
  final int currentPage;
  final int totalPages;
  final int totalHadiths;

  const HadithPageResult({
    required this.hadiths,
    required this.currentPage,
    required this.totalPages,
    required this.totalHadiths,
  });

  bool get hasMore => currentPage < totalPages;
}

// ─── Service ───────────────────────────────────────────────────────

class HadithService {
  static const _primary = 'https://hadith.api.greentechapps.com';
  static const _fallback = 'https://api.hadith.gading.dev';
  static const _timeout = Duration(seconds: 14);

  // Book display names — used when API doesn't return them
  static const Map<String, String> bookNames = {
    'bukhari': 'Sahih Bukhari',
    'muslim': 'Sahih Muslim',
    'abudawud': "Sunan Abi Dawud",
    'tirmidhi': "Jami' at-Tirmidhi",
    'nasai': "Sunan an-Nasa'i",
    'ibnmajah': 'Sunan Ibn Majah',
    'malik': 'Muwatta Malik',
    'ahmad': 'Musnad Ahmad',
  };

  // ── Paginated fetch ────────────────────────────────────────────
  Future<HadithPageResult> fetchPage({
    required String bookId,
    int page = 1,
    int limit = 20,
  }) async {
    final name = bookNames[bookId] ?? bookId;
    try {
      return await _fetchPrimary(
          bookId: bookId, bookName: name, page: page, limit: limit);
    } catch (_) {
      try {
        return await _fetchFallback(
            bookId: bookId, bookName: name, page: page, limit: limit);
      } catch (e) {
        throw Exception(
            'Failed to load hadiths. Check internet connection.\n$e');
      }
    }
  }

  // ── Search across all books ────────────────────────────────────
  Future<List<Hadith>> search(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      final uri = Uri.parse(
        '$_primary/api/search?q=${Uri.encodeQueryComponent(query)}&lang=en&limit=40',
      );
      final res = await http
          .get(uri, headers: {'Accept': 'application/json'}).timeout(_timeout);

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final raw = data['data'] as List<dynamic>? ?? [];
        return raw.map((j) {
          final bid = (j['bookId'] ?? 'unknown').toString();
          final bnam = bookNames[bid] ?? bid;
          return Hadith.fromPrimary(j as Map<String, dynamic>, bid, bnam);
        }).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // ── Simple list helper (backward compat) ──────────────────────
  Future<List<Hadith>> fetchHadiths(String bookId, {int page = 1}) async {
    final result = await fetchPage(bookId: bookId, page: page);
    return result.hadiths;
  }

  // ── Primary API ────────────────────────────────────────────────
  Future<HadithPageResult> _fetchPrimary({
    required String bookId,
    required String bookName,
    required int page,
    required int limit,
  }) async {
    final uri =
        Uri.parse('$_primary/api/$bookId?page=$page&limit=$limit&lang=en');
    final res = await http
        .get(uri, headers: {'Accept': 'application/json'}).timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Primary API HTTP ${res.statusCode}');
    }

    final data = json.decode(res.body);
    final raw = data['data'] as List<dynamic>? ?? [];
    final pagination = data['pagination'] as Map<String, dynamic>? ?? {};

    return HadithPageResult(
      hadiths: raw
          .map((j) =>
              Hadith.fromPrimary(j as Map<String, dynamic>, bookId, bookName))
          .toList(),
      currentPage: page,
      totalPages: pagination['pages'] as int? ?? 1,
      totalHadiths: pagination['total'] as int? ?? raw.length,
    );
  }

  // ── Fallback API ───────────────────────────────────────────────
  Future<HadithPageResult> _fetchFallback({
    required String bookId,
    required String bookName,
    required int page,
    required int limit,
  }) async {
    final start = (page - 1) * limit + 1;
    final end = page * limit;
    final uri = Uri.parse('$_fallback/books/$bookId?range=$start-$end');
    final res = await http
        .get(uri, headers: {'Accept': 'application/json'}).timeout(_timeout);

    if (res.statusCode != 200) {
      throw Exception('Fallback API HTTP ${res.statusCode}');
    }

    final data = json.decode(res.body) as Map<String, dynamic>;
    final raw = (data['hadiths']?['data'] as List<dynamic>?) ?? [];

    return HadithPageResult(
      hadiths: raw
          .map((j) =>
              Hadith.fromFallback(j as Map<String, dynamic>, bookId, bookName))
          .toList(),
      currentPage: page,
      totalPages: data['hadiths']?['last_page'] as int? ?? 1,
      totalHadiths: data['hadiths']?['total'] as int? ?? 0,
    );
  }
}
