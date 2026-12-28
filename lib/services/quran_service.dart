import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../data/surahs_data.dart';
import '../models/surah.dart';

class QuranLoadResult {
  const QuranLoadResult({
    required this.ayahs,
    required this.isFromCacheOrOffline,
    this.errorMessage,
  });

  final List<Ayah> ayahs;
  final bool isFromCacheOrOffline;
  final String? errorMessage;
}

class QuranService {
  static const String _cachePrefix = 'noor_surah_cache_v1_';
  static const String _basmalaPrefix = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ ';

  /// Loads a Surah's ayahs:
  /// 1. Built-in verified offline Surahs (Al-Fatihah, Al-Asr, Al-Kawthar, Al-Ikhlas, Al-Falaq, An-Nas).
  /// 2. Locally cached response in SharedPreferences.
  /// 3. Remote fetch from Al-Quran Cloud API (quran-uthmani edition).
  Future<QuranLoadResult> loadSurah(int surahNumber) async {
    final offline = offlineSurahs[surahNumber];
    if (offline != null) {
      return QuranLoadResult(ayahs: offline, isFromCacheOrOffline: true);
    }

    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString('$_cachePrefix$surahNumber');
    if (cached != null) {
      try {
        final decoded = (jsonDecode(cached) as List<dynamic>)
            .map((e) => Ayah.fromJson(e as Map<String, dynamic>))
            .toList();
        return QuranLoadResult(ayahs: decoded, isFromCacheOrOffline: true);
      } catch (_) {
        // Ignore corrupted cache and refetch.
      }
    }

    try {
      final uri = Uri.parse(
        'https://api.alquran.cloud/v1/surah/$surahNumber/quran-uthmani',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) {
        return const QuranLoadResult(
          ayahs: [],
          isFromCacheOrOffline: false,
          errorMessage: 'تعذر تحميل السورة الآن. يرجى المحاولة مرة أخرى.',
        );
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final data = body['data'] as Map<String, dynamic>;
      final rawAyahs = data['ayahs'] as List<dynamic>;
      final ayahs = rawAyahs.map((item) {
        final map = item as Map<String, dynamic>;
        final numInSurah = map['numberInSurah'] as int;
        var text = (map['text'] as String).trim();
        // Avoid duplicating Basmala on ayah 1 when displayed below the header banner.
        if (surahNumber != 1 &&
            surahNumber != 9 &&
            numInSurah == 1 &&
            text.startsWith(_basmalaPrefix)) {
          text = text.substring(_basmalaPrefix.length).trim();
        }
        return Ayah(numberInSurah: numInSurah, text: text);
      }).toList();

      await prefs.setString(
        '$_cachePrefix$surahNumber',
        jsonEncode(ayahs.map((a) => a.toJson()).toList()),
      );

      return QuranLoadResult(ayahs: ayahs, isFromCacheOrOffline: false);
    } catch (_) {
      return const QuranLoadResult(
        ayahs: [],
        isFromCacheOrOffline: false,
        errorMessage:
            'لا يوجد اتصال بالإنترنت لتحميل هذه السورة. افتحها مرة واحدة مع الإنترنت ليتم حفظها للقراءة بدون نت.',
      );
    }
  }

  /// Filters all 114 surahs by Arabic/English name or number, and optional revelation type.
  static List<SurahMeta> searchSurahs({
    required String query,
    String? revelationFilter, // null = all, 'مكية', 'مدنية'
  }) {
    final normalized = query.trim().toLowerCase();
    return allSurahs.where((surah) {
      if (revelationFilter != null && surah.revelationType != revelationFilter) {
        return false;
      }
      if (normalized.isEmpty) return true;
      return surah.arabicName.contains(normalized) ||
          surah.englishName.toLowerCase().contains(normalized) ||
          surah.number.toString() == normalized;
    }).toList();
  }
}
