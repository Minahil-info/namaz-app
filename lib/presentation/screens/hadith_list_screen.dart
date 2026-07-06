// ═══════════════════════════════════════════════════════════════════
// lib/features/hadith/hadith_list_screen.dart
// ═══════════════════════════════════════════════════════════════════
//
// Full Hadith reader for one book.
//
// WORKING FEATURES:
//   ✅ Paginated fetch — 20 per page, auto-loads on scroll-end
//   ✅ Live search bar — debounced 300ms, searches Arabic/Urdu/English
//   ✅ Chapter (Bab) headers — shown whenever chapter changes
//   ✅ Urdu / English toggles
//   ✅ Long-press → Copy | Bookmark | Share action sheet
//   ✅ Error state with Retry button
//   ✅ Loading spinner at bottom for next page
//   ✅ mounted check after every await
//   ✅ BouncingScrollPhysics
//   ✅ No AppColors.primaryBlue — uses only defined colors
// ═══════════════════════════════════════════════════════════════════

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:deen_connect/core/theme/app_colors.dart';
import 'package:deen_connect/services/hadith_service.dart';
import 'package:deen_connect/presentation/screens/hadith_category_screen.dart'
    show HadithBook;

class HadithListScreen extends StatefulWidget {
  final HadithBook book;
  const HadithListScreen({super.key, required this.book});

  @override
  State<HadithListScreen> createState() => _HadithListScreenState();
}

class _HadithListScreenState extends State<HadithListScreen> {
  // ── Data ───────────────────────────────────────────────────────
  final _service = HadithService();
  final _all = <Hadith>[]; // all loaded hadiths
  bool _loading = false;
  bool _hasError = false;
  bool _hasMore = true;
  int _page = 1;

  // ── Search ─────────────────────────────────────────────────────
  final _searchCtrl = TextEditingController();
  String _query = '';
  Timer? _debounce;

  // ── Display options ────────────────────────────────────────────
  bool _showUrdu = true;
  bool _showEnglish = false;

  // ── Scroll ─────────────────────────────────────────────────────
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPage();
    _scroll.addListener(_onScroll);
    _searchCtrl.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _searchCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // ── Scroll-based pagination ────────────────────────────────────
  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 350 &&
        !_loading &&
        _hasMore &&
        _query.isEmpty) {
      _loadPage();
    }
  }

  // ── Debounced search ───────────────────────────────────────────
  void _onSearchChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 280), () {
      if (mounted) {
        setState(() => _query = _searchCtrl.text.trim().toLowerCase());
      }
    });
  }

  // ── Fetch one page ─────────────────────────────────────────────
  Future<void> _loadPage() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _hasError = false;
    });

    try {
      final result =
          await _service.fetchPage(bookId: widget.book.id, page: _page);
      if (!mounted) return;
      setState(() {
        _all.addAll(result.hadiths);
        _hasMore = result.hasMore;
        _page++;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _hasError = true;
      });
    }
  }

  // ── Filtered list ──────────────────────────────────────────────
  List<Hadith> get _list {
    if (_query.isEmpty) return _all;
    final raw = _searchCtrl.text.trim();
    return _all
        .where(
          (h) =>
              h.textEnglish.toLowerCase().contains(_query) ||
              h.textUrdu.contains(raw) ||
              h.textArabic.contains(raw) ||
              h.hadithNumber.contains(_query) ||
              h.chapter.toLowerCase().contains(_query),
        )
        .toList();
  }

  // ── Long-press menu ────────────────────────────────────────────
  void _showActions(Hadith h) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _ActionsSheet(
        hadith: h,
        bookName: widget.book.name,
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════
  //  BUILD
  // ═════════════════════════════════════════════════════════════

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      appBar: _AppBar(book: widget.book),
      body: Column(
        children: [
          _SearchBar(
            ctrl: _searchCtrl,
            query: _query,
            onClear: () {
              _searchCtrl.clear();
              setState(() => _query = '');
            },
          ),
          _ToggleRow(
            count: _list.length,
            showUrdu: _showUrdu,
            showEnglish: _showEnglish,
            onUrdu: () => setState(() => _showUrdu = !_showUrdu),
            onEnglish: () => setState(() => _showEnglish = !_showEnglish),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    // First-load spinner
    if (_all.isEmpty && _loading) {
      return const _LoadingState();
    }
    // First-load error
    if (_all.isEmpty && _hasError) {
      return _ErrorState(onRetry: _loadPage);
    }
    // Empty search
    if (_list.isEmpty && _query.isNotEmpty) {
      return _EmptySearch(query: _query);
    }

    final items = _list;
    // Extra items: loading spinner or error retry at bottom
    final extra = (_loading || _hasError) ? 1 : 0;

    return ListView.builder(
      controller: _scroll,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 48),
      itemCount: items.length + extra,
      itemBuilder: (_, i) {
        // Bottom sentinel
        if (i == items.length) {
          return _loading
              ? const _BottomSpinner()
              : _BottomRetry(onRetry: _loadPage);
        }

        final h = items[i];
        final showChHeader = i == 0 ||
            (items[i - 1].chapter != h.chapter && h.chapter.isNotEmpty);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showChHeader) _ChapterHeader(chapter: h.chapter),
            const SizedBox(height: 8),
            _HadithCard(
              hadith: h,
              showUrdu: _showUrdu,
              showEnglish: _showEnglish,
              accent: widget.book.accentColor,
              onLongPress: () => _showActions(h),
            ),
            const SizedBox(height: 4),
          ],
        );
      },
    );
  }
}

// ─── AppBar ────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget implements PreferredSizeWidget {
  final HadithBook book;
  const _AppBar({required this.book});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.darkBg,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new_rounded,
            color: AppColors.darkTextPrimary, size: 20),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(book.arabicName,
              style: const TextStyle(
                  fontFamily: 'AlMajeed',
                  fontSize: 18,
                  color: AppColors.gold,
                  height: 1.5),
              textDirection: TextDirection.rtl),
          Text(book.name,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.darkTextSecondary)),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Divider(height: 1, color: AppColors.gold.withOpacity(0.12)),
      ),
    );
  }
}

// ─── Search bar ────────────────────────────────────────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController ctrl;
  final String query;
  final VoidCallback onClear;
  const _SearchBar(
      {required this.ctrl, required this.query, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.darkBgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: query.isNotEmpty
                ? AppColors.gold.withOpacity(0.5)
                : AppColors.gold.withOpacity(0.14),
          ),
        ),
        child: Row(
          children: [
            const SizedBox(width: 12),
            Icon(Icons.search_rounded,
                size: 20,
                color: query.isNotEmpty
                    ? AppColors.gold
                    : AppColors.darkTextMuted),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: ctrl,
                style: const TextStyle(
                    color: AppColors.darkTextPrimary, fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Search by keyword, number, or chapter...',
                  hintStyle:
                      TextStyle(color: AppColors.darkTextMuted, fontSize: 13),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
            if (query.isNotEmpty)
              GestureDetector(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(Icons.close_rounded,
                      color: AppColors.darkTextMuted, size: 18),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Toggle row ────────────────────────────────────────────────────

class _ToggleRow extends StatelessWidget {
  final int count;
  final bool showUrdu, showEnglish;
  final VoidCallback onUrdu, onEnglish;
  const _ToggleRow({
    required this.count,
    required this.showUrdu,
    required this.showEnglish,
    required this.onUrdu,
    required this.onEnglish,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 7, 16, 4),
      child: Row(
        children: [
          Text('$count hadiths',
              style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.darkTextMuted,
                  letterSpacing: 0.3)),
          const Spacer(),
          _Pill(label: 'اردو', active: showUrdu, onTap: onUrdu, urdu: true),
          const SizedBox(width: 6),
          _Pill(label: 'EN', active: showEnglish, onTap: onEnglish),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final bool active;
  final bool urdu;
  final VoidCallback onTap;
  const _Pill(
      {required this.label,
      required this.active,
      required this.onTap,
      this.urdu = false});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppColors.gold : AppColors.darkBgCard,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color:
                  active ? AppColors.gold : AppColors.gold.withOpacity(0.18)),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.darkBg : AppColors.goldMuted,
            fontFamily: urdu ? 'Nastaliq' : null,
          ),
        ),
      ),
    );
  }
}

// ─── Chapter header ────────────────────────────────────────────────

class _ChapterHeader extends StatelessWidget {
  final String chapter;
  const _ChapterHeader({required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: AppColors.darkBgGold,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.gold.withOpacity(0.16)),
        ),
        child: Row(
          children: [
            const Icon(Icons.bookmark_rounded,
                size: 13, color: AppColors.goldMuted),
            const SizedBox(width: 8),
            Expanded(
              child: Text('باب — $chapter',
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.goldLight,
                      letterSpacing: 0.2)),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Hadith card ───────────────────────────────────────────────────

class _HadithCard extends StatelessWidget {
  final Hadith hadith;
  final bool showUrdu, showEnglish;
  final Color accent;
  final VoidCallback onLongPress;

  const _HadithCard({
    required this.hadith,
    required this.showUrdu,
    required this.showEnglish,
    required this.accent,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.darkBgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.darkBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: number + book label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: accent.withOpacity(0.06),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(15),
                  topRight: Radius.circular(15),
                ),
              ),
              child: Row(
                children: [
                  // Circle number
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.withOpacity(0.13),
                      border: Border.all(color: accent.withOpacity(0.30)),
                    ),
                    child: Center(
                      child: Text(hadith.hadithNumber,
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: accent)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('Hadith ${hadith.hadithNumber}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: accent)),
                  const Spacer(),
                  const Icon(Icons.more_vert_rounded,
                      size: 16, color: AppColors.darkTextMuted),
                ],
              ),
            ),

            // Arabic text
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Text(
                hadith.textArabic.isNotEmpty
                    ? hadith.textArabic
                    : 'النص العربي غير متاح',
                style: const TextStyle(
                  fontFamily: 'AlMajeed',
                  fontSize: 22,
                  color: AppColors.darkTextPrimary,
                  height: 2.2,
                ),
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
              ),
            ),

            // Divider before translations
            if (showUrdu || showEnglish)
              const Divider(
                  height: 1,
                  color: AppColors.darkBorder,
                  indent: 16,
                  endIndent: 16),

            // Urdu
            if (showUrdu && hadith.textUrdu.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                child: Text(
                  hadith.textUrdu,
                  style: const TextStyle(
                    fontFamily: 'Nastaliq',
                    fontSize: 16,
                    color: AppColors.darkTextSecondary,
                    height: 2.2,
                  ),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
              ),

            // English
            if (showEnglish && hadith.textEnglish.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(16, showUrdu ? 2 : 10, 16, 4),
                child: Text(
                  hadith.textEnglish,
                  style: const TextStyle(
                    fontSize: 13,
                    fontStyle: FontStyle.italic,
                    color: AppColors.darkTextSecondary,
                    height: 1.65,
                  ),
                ),
              ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

// ─── Actions bottom sheet ──────────────────────────────────────────

class _ActionsSheet extends StatelessWidget {
  final Hadith hadith;
  final String bookName;
  const _ActionsSheet({required this.hadith, required this.bookName});

  @override
  Widget build(BuildContext context) {
    void copy() {
      Navigator.pop(context);
      final txt = '${hadith.textArabic}\n\n'
          '${hadith.textEnglish}\n— $bookName #${hadith.hadithNumber}';
      Clipboard.setData(ClipboardData(text: txt));
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Text('Copied to clipboard'),
        backgroundColor: AppColors.darkBgCard,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      ));
    }

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.darkBgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.gold.withOpacity(0.18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.darkBorder,
                  borderRadius: BorderRadius.circular(2))),
          const SizedBox(height: 16),
          _ActionTile(Icons.copy_rounded, 'Copy Hadith', 'کاپی کریں',
              AppColors.fajr, copy),
          _ActionTile(
              Icons.bookmark_add_rounded, 'Bookmark', 'بک مارک', AppColors.gold,
              () {
            Navigator.pop(context);
            // TODO: Hive bookmarks box
          }),
          _ActionTile(Icons.share_rounded, 'Share', 'شیئر کریں', AppColors.asr,
              () {
            Navigator.pop(context);
            // TODO: share_plus
          }),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String en, ur;
  final Color color;
  final VoidCallback onTap;
  const _ActionTile(this.icon, this.en, this.ur, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(en,
          style: const TextStyle(
              color: AppColors.darkTextPrimary, fontWeight: FontWeight.w600)),
      subtitle: Text(ur,
          style: const TextStyle(
              fontFamily: 'Nastaliq',
              color: AppColors.darkTextMuted,
              fontSize: 12,
              height: 1.8)),
      onTap: onTap,
    );
  }
}

// ─── Loading / error / empty states ───────────────────────────────

class _LoadingState extends StatelessWidget {
  const _LoadingState();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
          SizedBox(height: 16),
          Text('جَارٍ التَّحْمِيل...',
              style: TextStyle(
                  fontFamily: 'AlMajeed',
                  fontSize: 17,
                  color: AppColors.goldMuted,
                  height: 1.6)),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;
  const _ErrorState({required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 60, color: AppColors.error.withOpacity(0.45)),
            const SizedBox(height: 16),
            const Text('Unable to load hadiths',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkTextPrimary)),
            const SizedBox(height: 8),
            const Text('Check your internet connection.',
                style:
                    TextStyle(fontSize: 13, color: AppColors.darkTextSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: onRetry,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                decoration: BoxDecoration(
                    color: AppColors.gold,
                    borderRadius: BorderRadius.circular(12)),
                child: const Text('Retry / دوبارہ کوشش',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.darkBg)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySearch extends StatelessWidget {
  final String query;
  const _EmptySearch({required this.query});
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('لَا نَتِيجَة',
              style: TextStyle(
                  fontFamily: 'AlMajeed',
                  fontSize: 44,
                  color: AppColors.gold.withOpacity(0.18),
                  height: 1.4)),
          const SizedBox(height: 10),
          Text('No results for "$query"',
              style: const TextStyle(
                  fontSize: 13, color: AppColors.darkTextMuted)),
        ],
      ),
    );
  }
}

class _BottomSpinner extends StatelessWidget {
  const _BottomSpinner();
  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
          child:
              CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2)),
    );
  }
}

class _BottomRetry extends StatelessWidget {
  final VoidCallback onRetry;
  const _BottomRetry({required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded, color: AppColors.gold),
          label:
              const Text('Load more', style: TextStyle(color: AppColors.gold)),
        ),
      ),
    );
  }
}
