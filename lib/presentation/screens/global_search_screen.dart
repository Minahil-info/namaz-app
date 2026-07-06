// ═══════════════════════════════════════════════════════════════════
// lib/features/hadith/global_search_screen.dart
// ═══════════════════════════════════════════════════════════════════
//
// Global search across BOTH Quran and Hadith.
//
// FIXES vs old version:
//   ❌ google_fonts removed (no package needed)
//   ❌ AppColors.primaryBlue removed
//   ❌ QuranService.searchQuranLocal() removed
//      → Uses QuranDatabase.instance.search() instead
//        (same service we built for the Quran screen)
//   ✅ Dark Obsidian Gold theme throughout
//   ✅ Tab pre-selection via initialTab param
//   ✅ Debounced live search (no need to press Enter)
//   ✅ Quran results show surah name, ayah number, Arabic, Urdu, English
//   ✅ Hadith results show Arabic + translation + book + number
//   ✅ Loading, empty, error states
//   ✅ mounted checks after every await
//   ✅ BouncingScrollPhysics
// ═══════════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:deen_connect/core/theme/app_colors.dart';
import 'package:deen_connect/services/hadith_service.dart';
// ── Quran database from our previous work ─────────────────────────
// This uses QuranDatabase.instance which loads quran_text.json etc.
// Make sure QuranDatabase.instance.init() was called in main.dart.
import 'package:deen_connect/services/quran_database.dart';
import 'package:deen_connect/features/quran/quran_reader_screen.dart';
// ─────────────────────────────────────────────────────────────────
//  SCREEN
// ─────────────────────────────────────────────────────────────────

class GlobalSearchScreen extends StatefulWidget {
  /// 0 = Quran tab, 1 = Hadith tab (default: 0)
  final int initialTab;
  const GlobalSearchScreen({super.key, this.initialTab = 0});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabCtrl;
  final _searchCtrl = TextEditingController();
  final _hadithSvc = HadithService();

  // Results
  List<AyahData> _quranResults = [];
  List<Hadith> _hadithResults = [];

  // State
  bool _searching = false;
  bool _hasError = false;
  String _query = '';
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _tabCtrl =
        TabController(length: 2, vsync: this, initialIndex: widget.initialTab);
    _searchCtrl.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ── Debounce: search triggers 400ms after last keystroke ───────
  void _onTextChanged() {
    _debounce?.cancel();
    final text = _searchCtrl.text.trim();
    if (text.isEmpty) {
      setState(() {
        _query = '';
        _quranResults = [];
        _hadithResults = [];
        _searching = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () {
      _runSearch(text);
    });
  }

  // ── Actual search ──────────────────────────────────────────────
  Future<void> _runSearch(String q) async {
    if (q == _query) return; // avoid duplicate calls
    setState(() {
      _searching = true;
      _hasError = false;
      _query = q;
    });

    try {
      // Run both searches in parallel
      final results = await Future.wait([
        _searchQuran(q),
        _hadithSvc.search(q),
      ]);

      if (!mounted) return;
      setState(() {
        _quranResults = results[0] as List<AyahData>;
        _hadithResults = results[1] as List<Hadith>;
        _searching = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _hasError = true;
      });
    }
  }

  // Quran search — uses QuranDatabase (local, instant after init)
  Future<List<AyahData>> _searchQuran(String q) async {
    // QuranDatabase.search() handles RTL + LTR query matching
    return QuranDatabase.search(q);
  }

  // ─────────────────────────────────────────────────────────────
  //  BUILD
  // ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            _buildTabBar(),
            Expanded(
              child: _searching
                  ? _buildSearchingState()
                  : _hasError
                      ? _buildErrorState()
                      : _query.isEmpty
                          ? _buildIdleState()
                          : TabBarView(
                              controller: _tabCtrl,
                              children: [
                                _QuranResultsList(
                                    results: _quranResults, query: _query),
                                _HadithResultsList(
                                    results: _hadithResults, query: _query),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Top bar: back + search field ──────────────────────────────
  Widget _buildTopBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 16, 6),
      decoration: BoxDecoration(
        color: AppColors.darkBg,
        border: Border(
          bottom: BorderSide(color: AppColors.gold.withOpacity(0.10)),
        ),
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: AppColors.darkTextPrimary, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          // Search field
          Expanded(
            child: Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.darkBgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _query.isNotEmpty
                      ? AppColors.gold.withOpacity(0.50)
                      : AppColors.gold.withOpacity(0.15),
                ),
              ),
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: _query.isNotEmpty
                        ? AppColors.gold
                        : AppColors.darkTextMuted,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      style: const TextStyle(
                          color: AppColors.darkTextPrimary, fontSize: 14),
                      decoration: const InputDecoration(
                        hintText:
                            'Search Quran & Hadith... (صبر، نماز، patience)',
                        hintStyle: TextStyle(
                            color: AppColors.darkTextMuted, fontSize: 12),
                        border: InputBorder.none,
                        isDense: true,
                      ),
                      onSubmitted: (_) => _runSearch(_searchCtrl.text.trim()),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchCtrl.clear();
                        HapticFeedback.lightImpact();
                      },
                      child: const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Icon(Icons.close_rounded,
                            color: AppColors.darkTextMuted, size: 18),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Tab bar ────────────────────────────────────────────────────
  Widget _buildTabBar() {
    final qCount = _quranResults.length;
    final hCount = _hadithResults.length;

    return Container(
      color: AppColors.darkBg,
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      child: Container(
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.darkBgCard,
          borderRadius: BorderRadius.circular(11),
        ),
        child: TabBar(
          controller: _tabCtrl,
          indicator: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.circular(9),
            boxShadow: [
              BoxShadow(
                  color: AppColors.gold.withOpacity(0.30),
                  blurRadius: 8,
                  offset: const Offset(0, 2)),
            ],
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: AppColors.darkBg,
          unselectedLabelColor: AppColors.darkTextSecondary,
          labelStyle:
              const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          unselectedLabelStyle:
              const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
          tabs: [
            Tab(text: qCount > 0 ? 'Quran ($qCount)' : 'Quran'),
            Tab(text: hCount > 0 ? 'Hadith ($hCount)' : 'Hadith'),
          ],
        ),
      ),
    );
  }

  // ── Idle: show search hint ─────────────────────────────────────
  Widget _buildIdleState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'ابْحَث',
            style: TextStyle(
              fontFamily: 'AlMajeed',
              fontSize: 56,
              color: AppColors.gold.withOpacity(0.15),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          const Text('Search across Quran & Hadith',
              style: TextStyle(fontSize: 14, color: AppColors.darkTextMuted)),
          const SizedBox(height: 6),
          const Text('Supports Arabic, Urdu and English',
              style: TextStyle(fontSize: 12, color: AppColors.darkTextMuted)),
        ],
      ),
    );
  }

  // ── Searching spinner ──────────────────────────────────────────
  Widget _buildSearchingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
          SizedBox(height: 16),
          Text('Searching...',
              style: TextStyle(fontSize: 13, color: AppColors.darkTextMuted)),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.cloud_off_rounded,
              size: 56, color: AppColors.error.withOpacity(0.4)),
          const SizedBox(height: 12),
          const Text('Search failed. Check internet.',
              style:
                  TextStyle(fontSize: 13, color: AppColors.darkTextSecondary)),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => _runSearch(_query),
            child: const Text('Retry', style: TextStyle(color: AppColors.gold)),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  QURAN RESULTS LIST
// ─────────────────────────────────────────────────────────────────

class _QuranResultsList extends StatelessWidget {
  final List<AyahData> results;
  final String query;
  const _QuranResultsList({required this.results, required this.query});

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return _NoResults(query: query, source: 'Quran');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      itemCount: results.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _QuranResultCard(ayah: results[i]),
      ),
    );
  }
}

class _QuranResultCard extends StatelessWidget {
  final AyahData ayah;
  const _QuranResultCard({required this.ayah});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkBgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: surah:ayah badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.isha.withOpacity(0.07),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(13),
                topRight: Radius.circular(13),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.isha.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: AppColors.isha.withOpacity(0.30)),
                  ),
                  child: Text(
                    'Surah ${ayah.english} : ${ayah.english}',
                    style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.isha),
                  ),
                ),
                const Spacer(),
                Icon(Icons.menu_book_rounded,
                    size: 15, color: AppColors.isha.withOpacity(0.6)),
              ],
            ),
          ),

          // Arabic
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              ayah.arabic,
              style: const TextStyle(
                fontFamily: 'AlMajeed',
                fontSize: 20,
                color: AppColors.darkTextPrimary,
                height: 2.0,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
            ),
          ),

          const Divider(
              height: 1,
              color: AppColors.darkBorder,
              indent: 16,
              endIndent: 16),

          // Urdu
          if (ayah.urdu.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                ayah.urdu,
                style: const TextStyle(
                  fontFamily: 'Nastaliq',
                  fontSize: 15,
                  color: AppColors.darkTextSecondary,
                  height: 2.0,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ),

          // English
          if (ayah.english.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(
                ayah.english,
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: AppColors.darkTextSecondary,
                  height: 1.6,
                ),
              ),
            )
          else
            const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────
//  HADITH RESULTS LIST
// ─────────────────────────────────────────────────────────────────

class _HadithResultsList extends StatelessWidget {
  final List<Hadith> results;
  final String query;
  const _HadithResultsList({required this.results, required this.query});

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return _NoResults(query: query, source: 'Hadith');
    }
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      itemCount: results.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _HadithResultCard(hadith: results[i]),
      ),
    );
  }
}

class _HadithResultCard extends StatelessWidget {
  final Hadith hadith;
  const _HadithResultCard({required this.hadith});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkBgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.06),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(13),
                topRight: Radius.circular(13),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.gold.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(7),
                    border: Border.all(color: AppColors.gold.withOpacity(0.25)),
                  ),
                  child: Text(hadith.bookName,
                      style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.gold)),
                ),
                const SizedBox(width: 8),
                Text('#${hadith.hadithNumber}',
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.goldMuted)),
                const Spacer(),
                Icon(Icons.format_quote_rounded,
                    size: 14, color: AppColors.gold.withOpacity(0.5)),
              ],
            ),
          ),

          // Arabic
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Text(
              hadith.textArabic.isNotEmpty ? hadith.textArabic : '—',
              style: const TextStyle(
                fontFamily: 'AlMajeed',
                fontSize: 20,
                color: AppColors.darkTextPrimary,
                height: 2.0,
              ),
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const Divider(
              height: 1,
              color: AppColors.darkBorder,
              indent: 16,
              endIndent: 16),

          // Urdu (if available)
          if (hadith.textUrdu.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                hadith.textUrdu,
                style: const TextStyle(
                  fontFamily: 'Nastaliq',
                  fontSize: 14,
                  color: AppColors.darkTextSecondary,
                  height: 2.0,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),

          // English
          if (hadith.textEnglish.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                  16, hadith.textUrdu.isNotEmpty ? 4 : 10, 16, 12),
              child: Text(
                hadith.textEnglish,
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: AppColors.darkTextSecondary,
                  height: 1.6,
                ),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
            )
          else
            const SizedBox(height: 12),
        ],
      ),
    );
  }
}

// ─── No results ────────────────────────────────────────────────────

class _NoResults extends StatelessWidget {
  final String query;
  final String source;
  const _NoResults({required this.query, required this.source});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'لَا نَتِيجَة',
            style: TextStyle(
              fontFamily: 'AlMajeed',
              fontSize: 48,
              color: AppColors.gold.withOpacity(0.15),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text('No $source results for "$query"',
              style: const TextStyle(
                  fontSize: 13, color: AppColors.darkTextMuted)),
        ],
      ),
    );
  }
}
