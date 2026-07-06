// ═══════════════════════════════════════════════════════════════════
// lib/features/hadith/hadith_category_screen.dart
// ═══════════════════════════════════════════════════════════════════
//
// Entry point for the Hadith section.
// • Dark Obsidian Gold theme — matches AppColors exactly
// • 3D press-in animation on every book card
// • Header shows Arabic title + ornament divider
// • Al-Kutub al-Sittah section + Other Major Collections section
// • Search icon → GlobalSearchScreen (Hadith tab)
// • All 8 major books with Arabic names, author, hadith count
//
// NAVIGATION:
//   Home → HadithCategoryScreen → HadithListScreen
//   HadithCategoryScreen search icon → GlobalSearchScreen
// ═══════════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:deen_connect/core/theme/app_colors.dart';
import 'package:deen_connect/presentation/screens/hadith_list_screen.dart';
import 'package:deen_connect/presentation/screens/global_search_screen.dart';

// ─── Data model ────────────────────────────────────────────────────

class HadithBook {
  final String id;
  final String name;
  final String arabicName;
  final String author;
  final String description;
  final int totalHadiths;
  final Color accentColor;
  final IconData icon;
  final int sittahRank; // 1-6 = Al-Kutub al-Sittah, 7 = other

  const HadithBook({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.author,
    required this.description,
    required this.totalHadiths,
    required this.accentColor,
    required this.icon,
    required this.sittahRank,
  });
}

// ─── All 8 books (data embedded — no JSON/API needed for metadata) ─

const List<HadithBook> kAllHadithBooks = [
  HadithBook(
    id: 'bukhari',
    name: 'Sahih Bukhari',
    arabicName: 'صحيح البخاري',
    author: 'Imam Muhammad al-Bukhari',
    description:
        'Most authentic — compiled over 16 years from 600,000 narrations',
    totalHadiths: 7563,
    accentColor: Color(0xFF4A9870),
    icon: Icons.auto_stories_rounded,
    sittahRank: 1,
  ),
  HadithBook(
    id: 'muslim',
    name: 'Sahih Muslim',
    arabicName: 'صحيح مسلم',
    author: 'Imam Muslim ibn al-Hajjaj',
    description: 'Second most authentic — selected from 300,000 narrations',
    totalHadiths: 5362,
    accentColor: Color(0xFF5580A8),
    icon: Icons.menu_book_rounded,
    sittahRank: 2,
  ),
  HadithBook(
    id: 'abudawud',
    name: 'Sunan Abi Dawud',
    arabicName: 'سنن أبي داود',
    author: 'Abu Dawud al-Sijistani',
    description: 'Focus on fiqh — examined 500,000 narrations for this work',
    totalHadiths: 4800,
    accentColor: Color(0xFFCC6040),
    icon: Icons.library_books_rounded,
    sittahRank: 3,
  ),
  HadithBook(
    id: 'tirmidhi',
    name: "Jami' at-Tirmidhi",
    arabicName: 'جامع الترمذي',
    author: 'Imam Muhammad at-Tirmidhi',
    description: 'Contains grading for every hadith with scholarly commentary',
    totalHadiths: 3956,
    accentColor: Color(0xFF7060A8),
    icon: Icons.bookmarks_rounded,
    sittahRank: 4,
  ),
  HadithBook(
    id: 'nasai',
    name: "Sunan an-Nasa'i",
    arabicName: 'سنن النسائي',
    author: "Ahmad ibn Shu'ayb al-Nasa'i",
    description: 'Strictest isnad criteria among the six collections',
    totalHadiths: 5761,
    accentColor: Color(0xFFD4943A),
    icon: Icons.history_edu_rounded,
    sittahRank: 5,
  ),
  HadithBook(
    id: 'ibnmajah',
    name: 'Sunan Ibn Majah',
    arabicName: 'سنن ابن ماجه',
    author: 'Ibn Majah al-Qazwini',
    description: 'Sixth of Kutub al-Sittah — contains unique narrations',
    totalHadiths: 4341,
    accentColor: Color(0xFF6B9BD2),
    icon: Icons.import_contacts_rounded,
    sittahRank: 6,
  ),
  HadithBook(
    id: 'malik',
    name: 'Muwatta Malik',
    arabicName: 'موطأ مالك',
    author: 'Imam Malik ibn Anas',
    description: 'Oldest surviving collection — compiled in 8th century CE',
    totalHadiths: 1854,
    accentColor: Color(0xFF4CAF7D),
    icon: Icons.collections_bookmark_rounded,
    sittahRank: 7,
  ),
  HadithBook(
    id: 'ahmad',
    name: 'Musnad Ahmad',
    arabicName: 'مسند أحمد',
    author: 'Imam Ahmad ibn Hanbal',
    description: 'Largest collection — arranged by Companion narrators',
    totalHadiths: 27000,
    accentColor: Color(0xFFE07B54),
    icon: Icons.book_rounded,
    sittahRank: 7,
  ),
];

// ═══════════════════════════════════════════════════════════════════
//  SCREEN
// ═══════════════════════════════════════════════════════════════════

class HadithCategoryScreen extends StatelessWidget {
  const HadithCategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sittah = kAllHadithBooks.where((b) => b.sittahRank <= 6).toList();
    final others = kAllHadithBooks.where((b) => b.sittahRank == 7).toList();
    final total = kAllHadithBooks.fold(0, (s, b) => s + b.totalHadiths);

    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ── Collapsible header ───────────────────────────────
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.darkBg,
            title: const Text(
              'الحديث النبوي',
              style: TextStyle(
                fontFamily: 'AlMajeed',
                fontSize: 20,
                color: AppColors.gold,
                height: 1.5,
              ),
            ),
            centerTitle: true,
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded,
                    color: AppColors.goldLight),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const GlobalSearchScreen(initialTab: 1),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: _HadithHeader(),
            ),
          ),

          // ── Stats strip ──────────────────────────────────────
          SliverToBoxAdapter(
            child: _StatsStrip(
              totalBooks: kAllHadithBooks.length,
              totalHadiths: total,
            ),
          ),

          // ── Section: Al-Kutub al-Sittah ──────────────────────
          _sectionLabel(
              'الكتب الستة', 'Al-Kutub al-Sittah — The Six Authentic Books'),
          _booksGrid(sittah),

          // ── Section: Other Major Collections ─────────────────
          _sectionLabel('كتب أخرى', 'Other Major Collections'),
          _booksGrid(others),

          const SliverPadding(padding: EdgeInsets.only(bottom: 48)),
        ],
      ),
    );
  }

  SliverToBoxAdapter _sectionLabel(String arabic, String english) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.gold,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  arabic,
                  style: const TextStyle(
                    fontFamily: 'AlMajeed',
                    fontSize: 15,
                    color: AppColors.gold,
                    height: 1.5,
                  ),
                  textDirection: TextDirection.rtl,
                ),
                Text(
                  english,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.darkTextMuted,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  SliverPadding _booksGrid(List<HadithBook> books) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.76,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        delegate: SliverChildBuilderDelegate(
          (_, i) => _BookCard3D(book: books[i]),
          childCount: books.length,
        ),
      ),
    );
  }
}

// ─── Decorative header ─────────────────────────────────────────────

class _HadithHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.darkBg,
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'الحديث النبوي الشريف',
              style: TextStyle(
                fontFamily: 'AlMajeed',
                fontSize: 26,
                color: AppColors.gold,
                height: 1.8,
              ),
              textDirection: TextDirection.rtl,
            ),
            const Text(
              'Hadith Collections',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: AppColors.darkTextPrimary,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                    width: 55,
                    height: 1,
                    color: AppColors.gold.withOpacity(0.35)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('✦',
                      style: TextStyle(
                          color: AppColors.gold.withOpacity(0.65),
                          fontSize: 13)),
                ),
                Container(
                    width: 55,
                    height: 1,
                    color: AppColors.gold.withOpacity(0.35)),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'قَالَ رَسُولُ اللَّهِ ﷺ',
              style: TextStyle(
                fontFamily: 'AlMajeed',
                fontSize: 14,
                color: AppColors.darkTextSecondary,
                height: 1.6,
              ),
              textDirection: TextDirection.rtl,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Stats strip ───────────────────────────────────────────────────

class _StatsStrip extends StatelessWidget {
  final int totalBooks;
  final int totalHadiths;
  const _StatsStrip({required this.totalBooks, required this.totalHadiths});

  @override
  Widget build(BuildContext context) {
    final k = (totalHadiths / 1000).toStringAsFixed(0);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.darkBgGold,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.gold.withOpacity(0.20)),
        boxShadow: [
          BoxShadow(
            color: AppColors.gold.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatCell(
              value: '$totalBooks',
              label: 'Collections',
              icon: Icons.library_books_rounded),
          Container(
              width: 1, height: 36, color: AppColors.gold.withOpacity(0.15)),
          _StatCell(
              value: '$k K+',
              label: 'Total Hadiths',
              icon: Icons.format_quote_rounded),
          Container(
              width: 1, height: 36, color: AppColors.gold.withOpacity(0.15)),
          const _StatCell(
              value: 'Sahih',
              label: 'Authenticated',
              icon: Icons.verified_rounded),
        ],
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  const _StatCell(
      {required this.value, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.gold, size: 18),
        const SizedBox(height: 3),
        Text(value,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.gold)),
        Text(label,
            style: const TextStyle(
                fontSize: 9,
                color: AppColors.darkTextMuted,
                letterSpacing: 0.3)),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
//  3D ANIMATED BOOK CARD
// ═══════════════════════════════════════════════════════════════════

class _BookCard3D extends StatefulWidget {
  final HadithBook book;
  const _BookCard3D({required this.book});
  @override
  State<_BookCard3D> createState() => _BookCard3DState();
}

class _BookCard3DState extends State<_BookCard3D>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 120));
    _anim = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.book.accentColor;

    return GestureDetector(
      onTapDown: (_) => _ctrl.forward(),
      onTapCancel: () => _ctrl.reverse(),
      onTapUp: (_) async {
        await _ctrl.reverse();
        HapticFeedback.lightImpact();
        if (context.mounted) {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => HadithListScreen(book: widget.book),
              ));
        }
      },
      child: AnimatedBuilder(
        animation: _anim,
        builder: (_, child) {
          final s = 1.0 - _anim.value * 0.030;
          final dy = _anim.value * 2.0;
          final so = 0.22 - _anim.value * 0.16;
          return Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(
              scale: s,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.darkBgCard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.withOpacity(0.28), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                        color: c.withOpacity(so * 0.7),
                        blurRadius: 14,
                        offset: const Offset(0, 5)),
                    BoxShadow(
                        color: Colors.black.withOpacity(so * 1.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3)),
                  ],
                ),
                child: child,
              ),
            ),
          );
        },
        child: _CardBody(book: widget.book),
      ),
    );
  }
}

class _CardBody extends StatelessWidget {
  final HadithBook book;
  const _CardBody({required this.book});

  @override
  Widget build(BuildContext context) {
    final c = book.accentColor;
    return ClipRRect(
      borderRadius: BorderRadius.circular(17),
      child: Stack(
        children: [
          // Subtle colour wash top-right
          Positioned(
              top: -8,
              right: -8,
              child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle, color: c.withOpacity(0.07)))),

          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row: icon + rank badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: c.withOpacity(0.22)),
                      ),
                      child: Icon(book.icon, color: c, size: 22),
                    ),
                    if (book.sittahRank <= 6)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.gold.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.gold.withOpacity(0.22)),
                        ),
                        child: Text('#${book.sittahRank}',
                            style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.gold)),
                      ),
                  ],
                ),

                const SizedBox(height: 11),

                // Arabic name
                Text(
                  book.arabicName,
                  style: const TextStyle(
                    fontFamily: 'AlMajeed',
                    fontSize: 15,
                    color: AppColors.gold,
                    height: 1.5,
                  ),
                  textDirection: TextDirection.rtl,
                ),

                const SizedBox(height: 2),

                // English name
                Text(book.name,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkTextPrimary,
                        height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),

                const SizedBox(height: 3),

                // Author
                Text(book.author,
                    style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.darkTextMuted,
                        height: 1.4),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),

                const Spacer(),

                // Hadith count badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(
                    color: c.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: c.withOpacity(0.20)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.format_quote_rounded, size: 11, color: c),
                      const SizedBox(width: 5),
                      Text(_fmt(book.totalHadiths),
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: c)),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Read row
                Row(
                  children: [
                    Text('Read',
                        style: TextStyle(
                            fontSize: 11,
                            color: c,
                            fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Icon(Icons.arrow_forward_rounded, size: 14, color: c),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(int n) => n >= 1000 ? '${(n / 1000).toStringAsFixed(0)}K' : '$n';
}
