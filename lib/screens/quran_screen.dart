import 'package:material_ui/material_ui.dart';
import '../data/surahs_data.dart';
import '../models/surah.dart';
import '../services/audio_service.dart';
import '../services/quran_service.dart';
import '../theme/app_theme.dart';
import 'surah_reader_screen.dart';

class QuranScreen extends StatefulWidget {
  const QuranScreen({
    super.key,
    required this.lastRead,
    required this.bookmarks,
    required this.fontSize,
    required this.audioService,
    required this.onSaveLastRead,
    required this.onToggleBookmark,
    required this.onFontSizeChanged,
  });

  final LastReadState? lastRead;
  final List<BookmarkEntry> bookmarks;
  final double fontSize;
  final AudioService audioService;
  final ValueChanged<LastReadState> onSaveLastRead;
  final ValueChanged<BookmarkEntry> onToggleBookmark;
  final ValueChanged<double> onFontSizeChanged;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _revelationFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSurah(SurahMeta surah, {int? initialAyah}) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(
          surah: surah,
          initialAyah: initialAyah,
          fontSize: widget.fontSize,
          bookmarks: widget.bookmarks,
          audioService: widget.audioService,
          onSaveLastRead: widget.onSaveLastRead,
          onToggleBookmark: widget.onToggleBookmark,
          onFontSizeChanged: widget.onFontSizeChanged,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filtered = QuranService.searchSurahs(
      query: _query,
      revelationFilter: _revelationFilter,
    );

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('المصحف الشريف'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'السور (114)'),
              Tab(text: 'العلامات المرجعية'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Surahs list
            Column(
              children: [
                if (widget.lastRead != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _openSurah(
                        surahMetaByNumber(widget.lastRead!.surahNumber),
                        initialAyah: widget.lastRead!.ayahNumber,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            colors: [AppColors.emeraldLight, AppColors.emeraldDark],
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.bookmark_rounded,
                              color: AppColors.goldBright,
                              size: 26,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'متابعة القراءة',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.8),
                                      fontSize: 12,
                                    ),
                                  ),
                                  Text(
                                    'سورة ${widget.lastRead!.surahName} — آية ${widget.lastRead!.ayahNumber}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'ابحث باسم السورة أو رقمها...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: scheme.surface,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: scheme.outline),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: scheme.outline),
                      ),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'الكل',
                        selected: _revelationFilter == null,
                        onTap: () => setState(() => _revelationFilter = null),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'مكية',
                        selected: _revelationFilter == 'مكية',
                        onTap: () => setState(() => _revelationFilter = 'مكية'),
                      ),
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'مدنية',
                        selected: _revelationFilter == 'مدنية',
                        onTap: () => setState(() => _revelationFilter = 'مدنية'),
                      ),
                      const Spacer(),
                      Text(
                        '${filtered.length} سورة',
                        style: TextStyle(
                          fontSize: 12,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final surah = filtered[index];
                      final hasOffline = offlineSurahs.containsKey(surah.number);
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          onTap: () => _openSurah(surah),
                          leading: Container(
                            width: 42,
                            height: 42,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              surah.formattedNumber,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: scheme.primary,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Text(
                                'سورة ${surah.arabicName}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              if (hasOffline) ...[
                                const SizedBox(width: 6),
                                Icon(
                                  Icons.offline_pin_rounded,
                                  size: 16,
                                  color: scheme.primary,
                                ),
                              ],
                            ],
                          ),
                          subtitle: Text(
                            '${surah.revelationType} • ${surah.ayahCount} آية • الجزء ${surah.juz}',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'تشغيل التلاوة',
                            icon: Icon(
                              Icons.play_circle_outline_rounded,
                              color: scheme.primary,
                            ),
                            onPressed: () =>
                                widget.audioService.playSurah(surah.number),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            // Tab 2: Bookmarks
            widget.bookmarks.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmark_border_rounded,
                            size: 56,
                            color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'لا توجد علامات مرجعية بعد',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'اضغط على أي آية أثناء القراءة لحفظها هنا والرجوع إليها بسرعة.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: widget.bookmarks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final entry = widget.bookmarks[index];
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          onTap: () => _openSurah(
                            surahMetaByNumber(entry.surahNumber),
                            initialAyah: entry.ayahNumber,
                          ),
                          leading: const Icon(
                            Icons.bookmark_rounded,
                            color: AppColors.gold,
                          ),
                          title: Text(
                            'سورة ${entry.surahName} • آية ${entry.ayahNumber}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            entry.snippet,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: IconButton(
                            tooltip: 'إزالة العلامة',
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => widget.onToggleBookmark(entry),
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      visualDensity: VisualDensity.compact,
    );
  }
}
