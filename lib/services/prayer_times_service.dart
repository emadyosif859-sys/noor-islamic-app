import 'dart:math' as math;
import '../models/prayer_times.dart';

/// Pure-Dart astronomical prayer time calculator.
/// Uses the Egyptian General Authority of Survey (الهيئة المصرية العامة للمساحة):
///   - Fajr angle: 19.5°
///   - Isha angle: 17.5°
///   - Asr juristic: Shafi'i / Standard (shadow factor = 1)
class PrayerTimesService {
  const PrayerTimesService();

  static const double fajrAngle = 19.5;
  static const double ishaAngle = 17.5;
  static const double sunriseSunsetAngle = 0.833;

  DailyPrayerTimes calculate({
    required DateTime date,
    required CityLocation city,
    bool isDstEnabled = false,
  }) {
    final jd = _julianDate(date.year, date.month, date.day);
    final tz = city.timeZoneOffsetHours + (isDstEnabled ? 1.0 : 0.0);
    final lat = city.latitude;
    final lng = city.longitude;

    final d = jd - 2451545.0;
    final g = _fixAngle(357.529 + 0.98560028 * d);
    final q = _fixAngle(280.459 + 0.98564736 * d);
    final l = _fixAngle(q + 1.915 * _dSin(g) + 0.020 * _dSin(2 * g));
    final e = 23.439 - 0.00000036 * d;

    final ra = _dAtan2(_dCos(e) * _dSin(l), _dCos(l)) / 15.0;
    final eqT = q / 15.0 - _fixHour(ra);
    final decl = _dAsin(_dSin(e) * _dSin(l));

    final dhuhrHours = _fixHour(12.0 + tz - lng / 15.0 - eqT);

    final fajrHours = dhuhrHours - _hourAngle(lat, decl, fajrAngle);
    final sunriseHours = dhuhrHours - _hourAngle(lat, decl, sunriseSunsetAngle);
    final asrHours = dhuhrHours + _asrHourAngle(lat, decl, 1.0);
    final maghribHours = dhuhrHours + _hourAngle(lat, decl, sunriseSunsetAngle);
    final ishaHours = dhuhrHours + _hourAngle(lat, decl, ishaAngle);

    PrayerTimeEntry toEntry(PrayerType type, double hours) {
      final roundedMinutes = (hours * 60.0).round();
      final totalMinutes = ((roundedMinutes % 1440) + 1440) % 1440;
      final h = totalMinutes ~/ 60;
      final m = totalMinutes % 60;
      return PrayerTimeEntry(
        type: type,
        time: DateTime(date.year, date.month, date.day, h, m),
      );
    }

    return DailyPrayerTimes(
      date: DateTime(date.year, date.month, date.day),
      cityName: city.arabicName,
      entries: [
        toEntry(PrayerType.fajr, fajrHours),
        toEntry(PrayerType.sunrise, sunriseHours),
        toEntry(PrayerType.dhuhr, dhuhrHours),
        toEntry(PrayerType.asr, asrHours),
        toEntry(PrayerType.maghrib, maghribHours),
        toEntry(PrayerType.isha, ishaHours),
      ],
    );
  }

  double _hourAngle(double lat, double decl, double angleBelowHorizon) {
    final numerator = -_dSin(angleBelowHorizon) - _dSin(lat) * _dSin(decl);
    final denominator = _dCos(lat) * _dCos(decl);
    final cosH = (numerator / denominator).clamp(-1.0, 1.0);
    return _dAcos(cosH) / 15.0;
  }

  double _asrHourAngle(double lat, double decl, double shadowFactor) {
    final cot = shadowFactor + _dTan((lat - decl).abs());
    final angle = _dAcot(cot);
    return _hourAngle(lat, decl, -angle);
  }

  double _julianDate(int year, int month, int day) {
    var y = year;
    var m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final a = (y / 100).floor();
    final b = 2 - a + (a / 4).floor();
    return (365.25 * (y + 4716)).floor() +
        (30.6001 * (m + 1)).floor() +
        day +
        b -
        1524.5;
  }

  double _dToR(double d) => d * math.pi / 180.0;
  double _rToD(double r) => r * 180.0 / math.pi;
  double _dSin(double d) => math.sin(_dToR(d));
  double _dCos(double d) => math.cos(_dToR(d));
  double _dTan(double d) => math.tan(_dToR(d));
  double _dAsin(double x) => _rToD(math.asin(x));
  double _dAcos(double x) => _rToD(math.acos(x));
  double _dAtan2(double y, double x) => _rToD(math.atan2(y, x));
  double _dAcot(double x) => _rToD(math.atan(1.0 / x));

  double _fixAngle(double a) {
    final res = a - 360.0 * (a / 360.0).floor();
    return res < 0 ? res + 360.0 : res;
  }

  double _fixHour(double h) {
    final res = h - 24.0 * (h / 24.0).floor();
    return res < 0 ? res + 24.0 : res;
  }
}
