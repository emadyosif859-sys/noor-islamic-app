enum PrayerType {
  fajr('الفجر', true),
  sunrise('الشروق', false),
  dhuhr('الظهر', true),
  asr('العصر', true),
  maghrib('المغرب', true),
  isha('العشاء', true);

  const PrayerType(this.arabicName, this.hasAdhan);
  final String arabicName;
  final bool hasAdhan;
}

class PrayerTimeEntry {
  const PrayerTimeEntry({
    required this.type,
    required this.time,
  });

  final PrayerType type;
  final DateTime time;

  String format12HourArabic() {
    final hour24 = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final isPm = hour24 >= 12;
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    return '$hour12:$minute ${isPm ? 'م' : 'ص'}';
  }
}

class DailyPrayerTimes {
  const DailyPrayerTimes({
    required this.date,
    required this.cityName,
    required this.entries,
  });

  final DateTime date;
  final String cityName;
  final List<PrayerTimeEntry> entries;

  PrayerTimeEntry get fajr => entries[0];
  PrayerTimeEntry get sunrise => entries[1];
  PrayerTimeEntry get dhuhr => entries[2];
  PrayerTimeEntry get asr => entries[3];
  PrayerTimeEntry get maghrib => entries[4];
  PrayerTimeEntry get isha => entries[5];

  /// Returns the next obligatory prayer (including tomorrow's Fajr if after Isha).
  ({PrayerType type, DateTime time}) nextPrayer(DateTime now) {
    for (final entry in entries) {
      if (entry.type.hasAdhan && entry.time.isAfter(now)) {
        return (type: entry.type, time: entry.time);
      }
    }
    final tomorrowFajr = fajr.time.add(const Duration(days: 1));
    return (type: PrayerType.fajr, time: tomorrowFajr);
  }
}

class CityLocation {
  const CityLocation({
    required this.id,
    required this.arabicName,
    required this.latitude,
    required this.longitude,
    required this.timeZoneOffsetHours,
  });

  final String id;
  final String arabicName;
  final double latitude;
  final double longitude;
  final double timeZoneOffsetHours;
}
