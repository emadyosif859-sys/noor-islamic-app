import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/egypt_cities.dart';
import '../models/prayer_times.dart';
import '../models/surah.dart';
import '../services/hijri_date_service.dart';
import '../services/prayer_times_service.dart';
import '../theme/app_theme.dart';

class PrayerHomeScreen extends StatefulWidget {
  const PrayerHomeScreen({
    super.key,
    required this.selectedCity,
    required this.isDstEnabled,
    required this.hijriOffset,
    required this.adhanEnabledMap,
    required this.lastRead,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.onCityChanged,
    required this.onDstChanged,
    required this.onAdhanToggled,
    required this.onNavigateTab,
    required this.onOpenLastRead,
  });

  final CityLocation selectedCity;
  final bool isDstEnabled;
  final int hijriOffset;
  final Map<PrayerType, bool> adhanEnabledMap;
  final LastReadState? lastRead;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final ValueChanged<CityLocation> onCityChanged;
  final ValueChanged<bool> onDstChanged;
  final void Function(PrayerType type, bool enabled) onAdhanToggled;
  final ValueChanged<int> onNavigateTab;
  final VoidCallback onOpenLastRead;

  @override
  State<PrayerHomeScreen> createState() => _PrayerHomeScreenState();
}

class _PrayerHomeScreenState extends State<PrayerHomeScreen> {
  final _service = const PrayerTimesService();
  late DateTime _now;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatCountdown(Duration d) {
    final total = d.inSeconds < 0 ? 0 : d.inSeconds;
    final h = (total ~/ 3600).toString().padLeft(2, '0');
    final m = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void _showCityPicker() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.6,
          maxChildSize: 0.85,
          builder: (_, controller) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Text(
                      'اختر المدينة / المحافظة',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  SwitchListTile(
                    title: const Text('التوقيت الصيفي (+1 ساعة)'),
                    subtitle: const Text('فعّل الخيار خلال شهور التوقيت الصيفي في مصر'),
                    value: widget.isDstEnabled,
                    onChanged: (v) {
                      widget.onDstChanged(v);
                      Navigator.pop(ctx);
                    },
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.builder(
                      controller: controller,
                      itemCount: egyptCities.length,
                      itemBuilder: (_, index) {
                        final city = egyptCities[index];
                        final selected = city.id == widget.selectedCity.id;
                        return ListTile(
                          leading: Icon(
                            selected
                                ? Icons.check_circle
                                : Icons.location_on_outlined,
                            color: selected
                                ? Theme.of(context).colorScheme.primary
                                : null,
                          ),
                          title: Text(
                            city.arabicName,
                            style: TextStyle(
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                          ),
                          trailing: Text(
                            '${city.latitude.toStringAsFixed(2)}°، ${city.longitude.toStringAsFixed(2)}°',
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                          onTap: () {
                            widget.onCityChanged(city);
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
                ],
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
    final daily = _service.calculate(
      date: _now,
      city: widget.selectedCity,
      isDstEnabled: widget.isDstEnabled,
    );
    final next = daily.nextPrayer(_now);
    final remaining = next.time.difference(_now);
    final hijri = HijriDateService.fromGregorian(
      _now,
      dayOffset: widget.hijriOffset,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('نور — القرآن والأذان'),
        leading: IconButton(
          tooltip: widget.isDarkMode ? 'الوضع النهاري' : 'الوضع الليلي',
          icon: Icon(
            widget.isDarkMode
                ? Icons.light_mode_outlined
                : Icons.dark_mode_outlined,
          ),
          onPressed: widget.onToggleTheme,
        ),
        actions: [
          TextButton.icon(
            onPressed: _showCityPicker,
            icon: const Icon(Icons.location_on_outlined, size: 18),
            label: Text(widget.selectedCity.arabicName),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: widget.isDarkMode
                    ? const [Color(0xFF0F3D31), Color(0xFF08241C)]
                    : const [AppColors.emeraldLight, AppColors.emeraldDark],
              ),
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.45),
                width: 1.2,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: AppColors.goldBright.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        hijri.formatArabic(),
                        style: const TextStyle(
                          color: AppColors.goldBright,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      widget.selectedCity.arabicName,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  HijriDateService.formatGregorianArabic(_now),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.78),
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الصلاة القادمة',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            next.type.arabicName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'المتبقي للأذان',
                          style: TextStyle(
                            color: AppColors.goldBright.withValues(alpha: 0.9),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _formatCountdown(remaining),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'طريقة الحساب: الهيئة المصرية العامة للمساحة${widget.isDstEnabled ? ' • التوقيت الصيفي' : ''}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Quick actions grid
          Row(
            children: [
              Expanded(
                child: _QuickCard(
                  icon: Icons.menu_book_rounded,
                  title: widget.lastRead != null ? 'تابع القراءة' : 'المصحف الشريف',
                  subtitle: widget.lastRead != null
                      ? 'سورة ${widget.lastRead!.surahName} • آية ${widget.lastRead!.ayahNumber}'
                      : '114 سورة',
                  onTap: widget.lastRead != null
                      ? widget.onOpenLastRead
                      : () => widget.onNavigateTab(1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickCard(
                  icon: Icons.auto_awesome_rounded,
                  title: 'الأذكار والتسبيح',
                  subtitle: 'الصباح والمساء والمسبحة',
                  onTap: () => widget.onNavigateTab(2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickCard(
                  icon: Icons.headphones_rounded,
                  title: 'التلاوات الصوتية',
                  subtitle: 'كبار القراء والتحميل',
                  onTap: () => widget.onNavigateTab(3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickCard(
                  icon: Icons.explore_rounded,
                  title: 'القبلة والهجري',
                  subtitle: 'البوصلة والمناسبات',
                  onTap: () => widget.onNavigateTab(4),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Daily prayer times list
          Row(
            children: [
              const Text(
                'مواقيت الصلاة اليوم',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                'تنبيهات الأذان',
                style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < daily.entries.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
                  _PrayerRow(
                    entry: daily.entries[i],
                    isNext: daily.entries[i].type == next.type &&
                        daily.entries[i].time.day == next.time.day,
                    adhanEnabled:
                        widget.adhanEnabledMap[daily.entries[i].type] ??
                            daily.entries[i].type.hasAdhan,
                    onToggle: (v) =>
                        widget.onAdhanToggled(daily.entries[i].type, v),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickCard extends StatelessWidget {
  const _QuickCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: scheme.primary, size: 22),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.entry,
    required this.isNext,
    required this.adhanEnabled,
    required this.onToggle,
  });

  final PrayerTimeEntry entry;
  final bool isNext;
  final bool adhanEnabled;
  final ValueChanged<bool> onToggle;

  IconData _iconFor(PrayerType type) {
    switch (type) {
      case PrayerType.fajr:
        return Icons.nights_stay_outlined;
      case PrayerType.sunrise:
        return Icons.wb_twilight_rounded;
      case PrayerType.dhuhr:
        return Icons.wb_sunny_outlined;
      case PrayerType.asr:
        return Icons.sunny_snowing;
      case PrayerType.maghrib:
        return Icons.wb_twilight;
      case PrayerType.isha:
        return Icons.bedtime_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      color: isNext ? scheme.primaryContainer.withValues(alpha: 0.45) : null,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Icon(
            _iconFor(entry.type),
            color: isNext ? scheme.primary : scheme.onSurfaceVariant,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Text(
                  entry.type.arabicName,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
                    color: isNext ? scheme.primary : scheme.onSurface,
                  ),
                ),
                if (isNext) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'التالية',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Text(
            entry.format12HourArabic(),
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: isNext ? FontWeight.w800 : FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: 8),
          if (entry.type.hasAdhan)
            IconButton(
              tooltip: adhanEnabled ? 'إيقاف الأذان' : 'تفعيل الأذان',
              icon: Icon(
                adhanEnabled
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_off_outlined,
                color: adhanEnabled ? scheme.primary : scheme.onSurfaceVariant,
                size: 22,
              ),
              onPressed: () => onToggle(!adhanEnabled),
            )
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}
