import 'package:material_ui/material_ui.dart';
import '../data/egypt_cities.dart';
import '../data/surahs_data.dart';
import '../models/prayer_times.dart';
import '../models/surah.dart';
import '../services/ad_service.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/noor_banner_ad.dart';
import 'adhkar_screen.dart';
import 'audio_screen.dart';
import 'prayer_home_screen.dart';
import 'qibla_calendar_screen.dart';
import 'quran_screen.dart';
import 'surah_reader_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.storage,
    required this.audioService,
    required this.adService,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final StorageService storage;
  final AudioService audioService;
  final AdService adService;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  late CityLocation _selectedCity;
  late bool _isDstEnabled;
  late int _hijriOffset;
  late double _fontSize;
  late LastReadState? _lastRead;
  late List<BookmarkEntry> _bookmarks;
  late Map<PrayerType, bool> _adhanEnabledMap;

  @override
  void initState() {
    super.initState();
    _selectedCity = cityById(widget.storage.cityId);
    _isDstEnabled = widget.storage.isDstEnabled;
    _hijriOffset = widget.storage.hijriOffset;
    _fontSize = widget.storage.quranFontSize;
    _lastRead = widget.storage.lastRead;
    _bookmarks = widget.storage.bookmarks;
    _adhanEnabledMap = {
      for (final p in PrayerType.values) p: widget.storage.isAdhanEnabled(p),
    };
  }

  void _saveLastRead(LastReadState state) {
    setState(() => _lastRead = state);
    widget.storage.saveLastRead(state);
  }

  void _toggleBookmark(BookmarkEntry entry) {
    setState(() {
      final exists = _bookmarks.any((b) => b.id == entry.id);
      if (exists) {
        _bookmarks.removeWhere((b) => b.id == entry.id);
      } else {
        _bookmarks.insert(0, entry);
      }
    });
    widget.storage.saveBookmarks(_bookmarks);
  }

  void _openLastRead() {
    final last = _lastRead;
    if (last == null) {
      setState(() => _selectedIndex = 1);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderScreen(
          surah: surahMetaByNumber(last.surahNumber),
          initialAyah: last.ayahNumber,
          fontSize: _fontSize,
          bookmarks: _bookmarks,
          audioService: widget.audioService,
          onSaveLastRead: _saveLastRead,
          onToggleBookmark: _toggleBookmark,
          onFontSizeChanged: (size) {
            setState(() => _fontSize = size);
            widget.storage.setQuranFontSize(size);
          },
        ),
      ),
    );
  }

  void _onTabSelected(int index) {
    if (index == _selectedIndex) return;
    final previous = _selectedIndex;
    setState(() => _selectedIndex = index);
    // Keep Quran reading free of interstitial interruptions.
    if (index != 1 && previous != 1) {
      widget.adService.registerEligibleActionAndMaybeShow();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      PrayerHomeScreen(
        selectedCity: _selectedCity,
        isDstEnabled: _isDstEnabled,
        hijriOffset: _hijriOffset,
        adhanEnabledMap: _adhanEnabledMap,
        lastRead: _lastRead,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        onCityChanged: (city) {
          setState(() => _selectedCity = city);
          widget.storage.setCityId(city.id);
        },
        onDstChanged: (enabled) {
          setState(() => _isDstEnabled = enabled);
          widget.storage.setDstEnabled(enabled);
        },
        onAdhanToggled: (type, enabled) {
          setState(() => _adhanEnabledMap[type] = enabled);
          widget.storage.setAdhanEnabled(type, enabled);
        },
        onNavigateTab: _onTabSelected,
        onOpenLastRead: _openLastRead,
      ),
      QuranScreen(
        lastRead: _lastRead,
        bookmarks: _bookmarks,
        fontSize: _fontSize,
        audioService: widget.audioService,
        onSaveLastRead: _saveLastRead,
        onToggleBookmark: _toggleBookmark,
        onFontSizeChanged: (size) {
          setState(() => _fontSize = size);
          widget.storage.setQuranFontSize(size);
        },
      ),
      AdhkarScreen(
        initialTasbihTotal: widget.storage.tasbihTotal,
        onTasbihTotalChanged: widget.storage.setTasbihTotal,
      ),
      AudioScreen(audioService: widget.audioService),
      QiblaCalendarScreen(
        selectedCity: _selectedCity,
        hijriOffset: _hijriOffset,
        onHijriOffsetChanged: (offset) {
          setState(() => _hijriOffset = offset);
          widget.storage.setHijriOffset(offset);
        },
      ),
    ];

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: screens,
            ),
          ),
          // Mini player bar when a recitation is active (hidden on Audio tab)
          ListenableBuilder(
            listenable: widget.audioService,
            builder: (context, _) {
              final surah = widget.audioService.currentSurah;
              if (surah == null || _selectedIndex == 3) {
                return const SizedBox.shrink();
              }
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: const BoxDecoration(
                  color: AppColors.emeraldDark,
                  border: Border(
                    top: BorderSide(color: AppColors.gold, width: 1),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq_rounded,
                      color: AppColors.goldBright,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedIndex = 3),
                        child: Text(
                          'سورة ${surah.arabicName} • ${widget.audioService.selectedReciter.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        widget.audioService.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                      onPressed: widget.audioService.togglePlayPause,
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white70,
                        size: 20,
                      ),
                      onPressed: widget.audioService.stop,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              );
            },
          ),
          if (_selectedIndex != 1) const NoorBannerAd(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.mosque_outlined),
            selectedIcon: Icon(Icons.mosque_rounded),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'المصحف',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome_rounded),
            label: 'الأذكار',
          ),
          NavigationDestination(
            icon: Icon(Icons.headphones_outlined),
            selectedIcon: Icon(Icons.headphones_rounded),
            label: 'الصوتيات',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded),
            label: 'القبلة',
          ),
        ],
      ),
    );
  }
}
