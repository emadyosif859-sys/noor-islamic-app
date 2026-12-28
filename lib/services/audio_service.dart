import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import '../data/reciters_data.dart';
import '../data/surahs_data.dart';
import '../models/reciter.dart';
import '../models/surah.dart';

/// Manages streaming Quran recitations and offline MP3 downloads.
class AudioService extends ChangeNotifier {
  AudioService() {
    _player.playerStateStream.listen((state) {
      isPlaying = state.playing;
      isLoading = state.processingState == ProcessingState.loading ||
          state.processingState == ProcessingState.buffering;
      if (state.processingState == ProcessingState.completed) {
        isPlaying = false;
      }
      notifyListeners();
    });

    _player.positionStream.listen((pos) {
      position = pos;
      notifyListeners();
    });

    _player.durationStream.listen((dur) {
      duration = dur ?? Duration.zero;
      notifyListeners();
    });
  }

  final AudioPlayer _player = AudioPlayer();

  Reciter selectedReciter = famousReciters.first;
  SurahMeta? currentSurah;
  bool isPlaying = false;
  bool isLoading = false;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  String? errorMessage;

  final Set<String> _downloadedKeys = {};
  final Map<String, double> _downloadProgress = {};

  String _key(Reciter r, int surahNumber) => '${r.id}_$surahNumber';

  bool isDownloaded(Reciter reciter, int surahNumber) =>
      _downloadedKeys.contains(_key(reciter, surahNumber));

  double? downloadProgress(Reciter reciter, int surahNumber) =>
      _downloadProgress[_key(reciter, surahNumber)];

  Future<File?> _localFile(Reciter reciter, int surahNumber) async {
    if (kIsWeb) return null;
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/recitations/${reciter.id}');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    return File('${folder.path}/${surahNumber.toString().padLeft(3, '0')}.mp3');
  }

  Future<void> refreshDownloadsForReciter(Reciter reciter) async {
    if (kIsWeb) return;
    final dir = await getApplicationDocumentsDirectory();
    final folder = Directory('${dir.path}/recitations/${reciter.id}');
    if (!await folder.exists()) return;
    final files = folder.listSync().whereType<File>();
    for (final file in files) {
      final name = file.uri.pathSegments.last.replaceAll('.mp3', '');
      final number = int.tryParse(name);
      if (number != null) {
        _downloadedKeys.add(_key(reciter, number));
      }
    }
    notifyListeners();
  }

  void selectReciter(Reciter reciter) {
    selectedReciter = reciter;
    refreshDownloadsForReciter(reciter);
    notifyListeners();
  }

  Future<void> playSurah(int surahNumber, {Reciter? reciter}) async {
    final targetReciter = reciter ?? selectedReciter;
    selectedReciter = targetReciter;
    currentSurah = surahMetaByNumber(surahNumber);
    errorMessage = null;
    notifyListeners();

    try {
      final local = await _localFile(targetReciter, surahNumber);
      if (local != null && await local.exists()) {
        await _player.setFilePath(local.path);
      } else {
        await _player.setUrl(targetReciter.surahUrl(surahNumber));
      }
      await _player.play();
    } catch (_) {
      errorMessage = 'تعذر تشغيل التلاوة. تأكد من الاتصال بالإنترنت أو حمّل السورة.';
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (isPlaying) {
      await _player.pause();
    } else if (currentSurah != null) {
      await _player.play();
    }
  }

  Future<void> stop() async {
    await _player.stop();
    currentSurah = null;
    position = Duration.zero;
    duration = Duration.zero;
    notifyListeners();
  }

  Future<void> seek(Duration target) => _player.seek(target);

  Future<void> downloadSurah(Reciter reciter, int surahNumber) async {
    if (kIsWeb) return;
    final key = _key(reciter, surahNumber);
    if (_downloadProgress.containsKey(key)) return;

    _downloadProgress[key] = 0.0;
    errorMessage = null;
    notifyListeners();

    try {
      final request = http.Request('GET', Uri.parse(reciter.surahUrl(surahNumber)));
      final response = await request.send();
      if (response.statusCode != 200) {
        throw Exception('HTTP ${response.statusCode}');
      }
      final file = await _localFile(reciter, surahNumber);
      if (file == null) return;

      final contentLength = response.contentLength ?? 0;
      var received = 0;
      final sink = file.openWrite();

      await for (final chunk in response.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (contentLength > 0) {
          _downloadProgress[key] = (received / contentLength).clamp(0.0, 1.0);
          notifyListeners();
        }
      }
      await sink.close();

      _downloadProgress.remove(key);
      _downloadedKeys.add(key);
      notifyListeners();
    } catch (_) {
      _downloadProgress.remove(key);
      errorMessage = 'تعذر تحميل التلاوة. تحقق من الاتصال بالإنترنت.';
      notifyListeners();
    }
  }

  Future<void> deleteDownloadedSurah(Reciter reciter, int surahNumber) async {
    final file = await _localFile(reciter, surahNumber);
    if (file != null && await file.exists()) {
      await file.delete();
    }
    _downloadedKeys.remove(_key(reciter, surahNumber));
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
