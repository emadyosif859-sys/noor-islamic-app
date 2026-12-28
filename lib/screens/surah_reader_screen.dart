import 'package:material_ui/material_ui.dart';
import '../models/surah.dart';
import '../services/audio_service.dart';
import '../services/quran_service.dart';
import '../theme/app_theme.dart';

class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.surah,
    required this.fontSize,
    required this.bookmarks,
    required this.audioService,
    required this.onSaveLastRead,
    required this.onToggleBookmark,
    required this.onFontSizeChanged,
    this.initialAyah,
  });

  final SurahMeta surah;
  final int? initialAyah;
  final double fontSize;
  final List<BookmarkEntry> bookmarks;
  final AudioService audioService;
  final ValueChanged<LastReadState> onSaveLastRead;
  final ValueChanged<BookmarkEntry> onToggleBookmark;
  final ValueChanged<double> onFontSizeChanged;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final _quranService = QuranService();
  late double _fontSize;
  late List<BookmarkEntry> _localBookmarks;
  QuranLoadResult? _result;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fontSize = widget.fontSize;
    _localBookmarks = List<BookmarkEntry>.from(widget.bookmarks);
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await _quranService.loadSurah(widget.surah.number);
    if (!mounted) return;
    setState(() {
      _result = res;
      _loading = false;
    });
    if (res.ayahs.isNotEmpty) {
      widget.onSaveLastRead(
        LastReadState(
          surahNumber: widget.surah.number,
          surahName: widget.surah.arabicName,
          ayahNumber: widget.initialAyah ?? 1,
        ),
      );
    }
  }

  bool _isBookmarked(int ayahNumber) => _localBookmarks.any(
        (b) => b.surahNumber == widget.surah.number && b.ayahNumber == ayahNumber,
      );

  void _toggleBookmark(Ayah ayah) {
    final entry = BookmarkEntry(
      surahNumber: widget.surah.number,
      surahName: widget.surah.arabicName,
      ayahNumber: ayah.numberInSurah,
      snippet: ayah.text,
      savedAt: DateTime.now(),
    );
    widget.onToggleBookmark(entry);
    setState(() {
      final exists = _isBookmarked(ayah.numberInSurah);
      if (exists) {
        _localBookmarks.removeWhere((b) => b.id == entry.id);
      } else {
        _localBookmarks.insert(0, entry);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isBookmarked(ayah.numberInSurah)
              ? 'تم حفظ الآية ${ayah.numberInSurah} في العلامات المرجعية'
              : 'تمت إزالة العلامة المرجعية',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showFontSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (_, setSheetState) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'حجم خط المصحف',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                      style: TextStyle(fontSize: _fontSize, height: 1.9),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('أ', style: TextStyle(fontSize: 14)),
                        Expanded(
                          child: Slider(
                            min: 18,
                            max: 38,
                            divisions: 10,
                            value: _fontSize,
                            onChanged: (v) {
                              setSheetState(() => _fontSize = v);
                              setState(() => _fontSize = v);
                              widget.onFontSizeChanged(v);
                            },
                          ),
                        ),
                        const Text('أ', style: TextStyle(fontSize: 26)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final showBasmala = widget.surah.number != 1 && widget.surah.number != 9;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text('سورة ${widget.surah.arabicName}'),
          actions: [
            IconButton(
              tooltip: 'حجم الخط',
              icon: const Icon(Icons.text_fields_rounded),
              onPressed: _showFontSheet,
            ),
            IconButton(
              tooltip: 'استماع للتلاوة',
              icon: const Icon(Icons.headphones_rounded),
              onPressed: () => widget.audioService.playSurah(widget.surah.number),
            ),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : (_result?.ayahs.isEmpty ?? true)
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(28),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.wifi_off_rounded,
                            size: 56,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _result?.errorMessage ?? 'تعذر تحميل السورة.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 15, height: 1.6),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _load,
                            icon: const Icon(Icons.refresh),
                            label: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
                    children: [
                      // Ornate Surah Header
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 18,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          gradient: const LinearGradient(
                            colors: [
                              AppColors.emeraldLight,
                              AppColors.emeraldDark,
                            ],
                          ),
                          border: Border.all(
                            color: AppColors.goldBright.withValues(alpha: 0.6),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'سُورَةُ ${widget.surah.arabicName}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${widget.surah.revelationType} • ${widget.surah.ayahCount} آية • الجزء ${widget.surah.juz}',
                              style: TextStyle(
                                color: AppColors.goldBright.withValues(alpha: 0.95),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (showBasmala) ...[
                        const SizedBox(height: 20),
                        Center(
                          child: Text(
                            'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                            style: TextStyle(
                              fontSize: _fontSize,
                              fontWeight: FontWeight.w600,
                              color: scheme.primary,
                              height: 1.8,
                            ),
                          ),
                        ),
                      ],

                      const SizedBox(height: 16),

                      for (final ayah in _result!.ayahs) ...[
                        _AyahCard(
                          ayah: ayah,
                          fontSize: _fontSize,
                          isBookmarked: _isBookmarked(ayah.numberInSurah),
                          onBookmark: () => _toggleBookmark(ayah),
                          onMarkLastRead: () {
                            widget.onSaveLastRead(
                              LastReadState(
                                surahNumber: widget.surah.number,
                                surahName: widget.surah.arabicName,
                                ayahNumber: ayah.numberInSurah,
                              ),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'تم حفظ موضع القراءة عند الآية ${ayah.numberInSurah}',
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                    ],
                  ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({
    required this.ayah,
    required this.fontSize,
    required this.isBookmarked,
    required this.onBookmark,
    required this.onMarkLastRead,
  });

  final Ayah ayah;
  final double fontSize;
  final bool isBookmarked;
  final VoidCallback onBookmark;
  final VoidCallback onMarkLastRead;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${ayah.text} ﴿${ayah.numberInSurah}﴾',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: fontSize,
                height: 2.0,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                TextButton.icon(
                  onPressed: onMarkLastRead,
                  icon: Icon(
                    Icons.flag_outlined,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                  label: Text(
                    'حفظ الموضع',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                const Spacer(),
                IconButton(
                  tooltip: isBookmarked ? 'إزالة العلامة' : 'إضافة علامة مرجعية',
                  icon: Icon(
                    isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    color: isBookmarked ? AppColors.gold : scheme.onSurfaceVariant,
                  ),
                  onPressed: onBookmark,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
