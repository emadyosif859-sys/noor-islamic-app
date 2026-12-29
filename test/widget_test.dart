import 'package:flutter_test/flutter_test.dart';
import 'package:noor_app/config/ad_config.dart';
import 'package:noor_app/data/egypt_cities.dart';
import 'package:noor_app/data/reciters_data.dart';
import 'package:noor_app/data/surahs_data.dart';
import 'package:noor_app/services/hijri_date_service.dart';
import 'package:noor_app/services/prayer_times_service.dart';
import 'package:noor_app/services/qibla_service.dart';
import 'package:noor_app/services/quran_service.dart';

void main() {
  group('PrayerTimesService (Egyptian Survey)', () {
    test('calculates ordered realistic Cairo times', () {
      const service = PrayerTimesService();
      final cairo = cityById('cairo');
      final times = service.calculate(
        date: DateTime(2026, 12, 28),
        city: cairo,
        isDstEnabled: false,
      );

      expect(times.entries.length, 6);
      expect(times.fajr.time.isBefore(times.sunrise.time), isTrue);
      expect(times.sunrise.time.isBefore(times.dhuhr.time), isTrue);
      expect(times.dhuhr.time.isBefore(times.asr.time), isTrue);
      expect(times.asr.time.isBefore(times.maghrib.time), isTrue);
      expect(times.maghrib.time.isBefore(times.isha.time), isTrue);

      // In late December in Cairo (UTC+2), Fajr is ~5:15 AM, Dhuhr ~11:57 AM, Maghrib ~5:03 PM
      expect(times.fajr.time.hour, inInclusiveRange(4, 6));
      expect(times.dhuhr.time.hour, inInclusiveRange(11, 13));
      expect(times.maghrib.time.hour, inInclusiveRange(16, 18));
    });

    test('DST toggle shifts prayer times by +1 hour', () {
      const service = PrayerTimesService();
      final cairo = cityById('cairo');
      final std = service.calculate(
        date: DateTime(2026, 6, 21),
        city: cairo,
        isDstEnabled: false,
      );
      final dst = service.calculate(
        date: DateTime(2026, 6, 21),
        city: cairo,
        isDstEnabled: true,
      );
      expect(dst.dhuhr.time.difference(std.dhuhr.time).inMinutes, 60);
    });
  });

  group('QiblaService', () {
    test('computes accurate Cairo Qibla bearing and distance', () {
      final cairo = cityById('cairo');
      final qibla = QiblaService.calculate(cairo.latitude, cairo.longitude);
      // Cairo to Makkah is ~136° (Southeast), ~1287 km
      expect(qibla.bearingDegrees, closeTo(136.0, 2.0));
      expect(qibla.distanceKm, closeTo(1287.0, 20.0));
      expect(qibla.cardinalDirectionArabic, 'الجنوب الشرقي');
    });
  });

  group('HijriDateService', () {
    test('converts known Gregorian date and formats Arabic', () {
      final hijri = HijriDateService.fromGregorian(DateTime(2026, 12, 28));
      expect(hijri.year, inInclusiveRange(1447, 1449));
      expect(hijri.month, inInclusiveRange(1, 12));
      expect(hijri.day, inInclusiveRange(1, 30));
      expect(hijri.formatArabic().endsWith('هـ'), isTrue);
    });
  });

  group('Quran data & search', () {
    test('contains all 114 surahs with verified offline subset', () {
      expect(allSurahs.length, 114);
      expect(allSurahs.first.arabicName, 'الفاتحة');
      expect(allSurahs.last.arabicName, 'الناس');
      expect(offlineSurahs[1]?.length, 7);
      expect(offlineSurahs[112]?.length, 4);
      expect(offlineSurahs[114]?.length, 6);
    });

    test('filters surahs by Arabic name and revelation type', () {
      final yasin = QuranService.searchSurahs(query: 'يس');
      expect(yasin.map((s) => s.number), contains(36));

      final medinan = QuranService.searchSurahs(
        query: '',
        revelationFilter: 'مدنية',
      );
      expect(medinan.every((s) => s.revelationType == 'مدنية'), isTrue);
      expect(medinan.length, 28);
    });

    test('builds valid MP3Quran URLs for famous reciters', () {
      final husary = reciterById('husary');
      expect(husary.surahUrl(1), endsWith('/001.mp3'));
      expect(husary.surahUrl(114), endsWith('/114.mp3'));
    });
  });

  group('AdConfig', () {
    test('uses valid AdMob App ID and cooldown defaults', () {
      expect(
        AdConfig.androidAppId,
        matches(RegExp(r'^ca-app-pub-\d{16}~\d{10}$')),
      );
      expect(AdConfig.interstitialCooldown.inMinutes, greaterThanOrEqualTo(3));
      expect(AdConfig.tabSwitchesBeforeInterstitial, greaterThanOrEqualTo(3));
    });
  });
}
