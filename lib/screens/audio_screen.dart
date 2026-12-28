import 'package:material_ui/material_ui.dart';
import '../data/reciters_data.dart';
import '../services/audio_service.dart';
import '../services/quran_service.dart';
import '../theme/app_theme.dart';

class AudioScreen extends StatefulWidget {
  const AudioScreen({
    super.key,
    required this.audioService,
  });

  final AudioService audioService;

  @override
  State<AudioScreen> createState() => _AudioScreenState();
}

class _AudioScreenState extends State<AudioScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    widget.audioService.refreshDownloadsForReciter(
      widget.audioService.selectedReciter,
    );
  }

  String _formatDuration(Duration d) {
    final total = d.inSeconds;
    final h = total ~/ 3600;
    final m = ((total % 3600) ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final audio = widget.audioService;

    return ListenableBuilder(
      listenable: audio,
      builder: (context, _) {
        final surahs = QuranService.searchSurahs(query: _query);
        final current = audio.currentSurah;
        final maxSec =
            audio.duration.inSeconds > 0 ? audio.duration.inSeconds.toDouble() : 1.0;
        final posSec =
            audio.position.inSeconds.toDouble().clamp(0.0, maxSec);

        return Scaffold(
          appBar: AppBar(
            title: const Text('التلاوات الصوتية'),
          ),
          body: Column(
            children: [
              // Reciters strip
              SizedBox(
                height: 108,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  scrollDirection: Axis.horizontal,
                  itemCount: famousReciters.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                  itemBuilder: (_, index) {
                    final reciter = famousReciters[index];
                    final selected = reciter.id == audio.selectedReciter.id;
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => audio.selectReciter(reciter),
                      child: Container(
                        width: 168,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: selected
                              ? AppColors.emerald
                              : scheme.surface,
                          border: Border.all(
                            color: selected
                                ? AppColors.goldBright
                                : scheme.outline,
                            width: selected ? 1.5 : 1,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              reciter.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                                color: selected ? Colors.white : scheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              reciter.style,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: selected
                                    ? Colors.white.withValues(alpha: 0.8)
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              reciter.country,
                              style: TextStyle(
                                fontSize: 11,
                                color: selected
                                    ? AppColors.goldBright
                                    : scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              if (current != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [AppColors.emeraldLight, AppColors.emeraldDark],
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'سورة ${current.arabicName}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    audio.selectedReciter.name,
                                    style: TextStyle(
                                      color: AppColors.goldBright.withValues(alpha: 0.95),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                audio.isLoading
                                    ? Icons.hourglass_top_rounded
                                    : audio.isPlaying
                                        ? Icons.pause_circle_filled_rounded
                                        : Icons.play_circle_filled_rounded,
                                color: Colors.white,
                                size: 42,
                              ),
                              onPressed: audio.togglePlayPause,
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.stop_rounded,
                                color: Colors.white70,
                              ),
                              onPressed: audio.stop,
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppColors.goldBright,
                            inactiveTrackColor: Colors.white24,
                            thumbColor: AppColors.goldBright,
                          ),
                          child: Slider(
                            value: posSec,
                            max: maxSec,
                            onChanged: (v) =>
                                audio.seek(Duration(seconds: v.toInt())),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _formatDuration(audio.position),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              _formatDuration(audio.duration),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

              if (audio.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Text(
                    audio.errorMessage!,
                    style: TextStyle(color: scheme.error, fontSize: 12.5),
                  ),
                ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'ابحث عن سورة للاستماع أو التحميل...',
                    prefixIcon: const Icon(Icons.search),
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
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),

              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: surahs.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final surah = surahs[index];
                    final isCurrent = current?.number == surah.number;
                    final downloaded =
                        audio.isDownloaded(audio.selectedReciter, surah.number);
                    final dlProgress = audio.downloadProgress(
                      audio.selectedReciter,
                      surah.number,
                    );

                    return Card(
                      child: ListTile(
                        leading: IconButton(
                          icon: Icon(
                            isCurrent && audio.isPlaying
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_fill_rounded,
                            color: scheme.primary,
                            size: 32,
                          ),
                          onPressed: () {
                            if (isCurrent) {
                              audio.togglePlayPause();
                            } else {
                              audio.playSurah(surah.number);
                            }
                          },
                        ),
                        title: Text(
                          'سورة ${surah.arabicName}',
                          style: TextStyle(
                            fontWeight:
                                isCurrent ? FontWeight.w800 : FontWeight.w600,
                            color: isCurrent ? scheme.primary : null,
                          ),
                        ),
                        subtitle: Text(
                          '${surah.ayahCount} آية${downloaded ? ' • محفوظة بدون نت' : ''}',
                          style: TextStyle(
                            fontSize: 12,
                            color: downloaded
                                ? AppColors.emerald
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                        trailing: dlProgress != null
                            ? SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  value: dlProgress > 0 ? dlProgress : null,
                                  strokeWidth: 3,
                                ),
                              )
                            : downloaded
                                ? IconButton(
                                    tooltip: 'حذف التحميل',
                                    icon: const Icon(
                                      Icons.offline_pin_rounded,
                                      color: AppColors.emerald,
                                    ),
                                    onPressed: () => audio.deleteDownloadedSurah(
                                      audio.selectedReciter,
                                      surah.number,
                                    ),
                                  )
                                : IconButton(
                                    tooltip: 'تحميل للاستماع بدون نت',
                                    icon: const Icon(Icons.download_rounded),
                                    onPressed: () => audio.downloadSurah(
                                      audio.selectedReciter,
                                      surah.number,
                                    ),
                                  ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
