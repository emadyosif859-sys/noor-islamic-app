class HijriDate {
  const HijriDate({
    required this.year,
    required this.month,
    required this.day,
  });

  final int year;
  final int month; // 1..12
  final int day; // 1..30

  String get monthName => HijriDateService.monthNames[month - 1];

  String formatArabic() => '$day $monthName $year هـ';
}

class IslamicEvent {
  const IslamicEvent({
    required this.month,
    required this.day,
    required this.title,
  });

  final int month;
  final int day;
  final String title;
}

/// Pure-Dart Gregorian <-> Hijri converter (Kuwaiti tabular astronomical algorithm).
class HijriDateService {
  static const List<String> monthNames = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  static const List<String> weekdayNames = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> gregorianMonths = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<IslamicEvent> majorEvents = [
    IslamicEvent(month: 1, day: 1, title: 'رأس السنة الهجرية'),
    IslamicEvent(month: 1, day: 10, title: 'يوم عاشوراء'),
    IslamicEvent(month: 3, day: 12, title: 'المولد النبوي الشريف'),
    IslamicEvent(month: 7, day: 27, title: 'الإسراء والمعراج'),
    IslamicEvent(month: 8, day: 15, title: 'ليلة النصف من شعبان'),
    IslamicEvent(month: 9, day: 1, title: 'بداية شهر رمضان المبارك'),
    IslamicEvent(month: 9, day: 27, title: 'ليلة القدر (المرجّحة)'),
    IslamicEvent(month: 10, day: 1, title: 'عيد الفطر المبارك'),
    IslamicEvent(month: 12, day: 9, title: 'يوم عرفة'),
    IslamicEvent(month: 12, day: 10, title: 'عيد الأضحى المبارك'),
  ];

  static String formatGregorianArabic(DateTime date) {
    final weekday = weekdayNames[date.weekday - 1];
    final month = gregorianMonths[date.month - 1];
    return '$weekday، ${date.day} $month ${date.year}';
  }

  /// Converts a Gregorian [DateTime] to [HijriDate] with optional [dayOffset] (-2..+2).
  static HijriDate fromGregorian(DateTime date, {int dayOffset = 0}) {
    final adjusted = date.add(Duration(days: dayOffset));
    final day = adjusted.day;
    final month = adjusted.month;
    final year = adjusted.year;

    final int jd;
    if (year > 1582 ||
        (year == 1582 && month > 10) ||
        (year == 1582 && month == 10 && day > 14)) {
      jd = ((1461 * (year + 4800 + ((month - 14) / 12).truncate())) / 4)
              .truncate() +
          ((367 * (month - 2 - 12 * ((month - 14) / 12).truncate())) / 12)
              .truncate() -
          ((3 * ((year + 4900 + ((month - 14) / 12).truncate()) / 100)
                      .truncate()) /
                  4)
              .truncate() +
          day -
          32075;
    } else {
      jd = 367 * year -
          ((7 * (year + 5001 + ((month - 9) / 7).truncate())) / 4).truncate() +
          ((275 * month) / 9).truncate() +
          day +
          1729777;
    }

    var l = jd - 1948440 + 10632;
    final n = ((l - 1) / 10631).truncate();
    l = l - 10631 * n + 354;
    final j = (((10985 - l) / 5316).truncate()) *
            (((50 * l) / 17719).truncate()) +
        ((l / 5670).truncate()) * (((43 * l) / 15238).truncate());
    l = l -
        (((30 - j) / 15).truncate()) * (((17719 * j) / 50).truncate()) -
        ((j / 16).truncate()) * (((15238 * j) / 43).truncate()) +
        29;
    final hMonth = ((24 * l) / 709).truncate();
    final hDay = l - ((709 * hMonth) / 24).truncate();
    final hYear = 30 * n + j - 30;

    return HijriDate(year: hYear, month: hMonth, day: hDay);
  }

  /// Returns length of a Hijri month (29 or 30 days) using the tabular rule.
  static int daysInMonth(int year, int month) {
    if (month.isOdd) return 30;
    if (month == 12 && isLeapYear(year)) return 30;
    return 29;
  }

  static bool isLeapYear(int year) {
    const leapYears = {2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29};
    return leapYears.contains(year % 30);
  }

  /// Returns the Islamic event on a given Hijri day, if any.
  static IslamicEvent? eventOn(int month, int day) {
    for (final e in majorEvents) {
      if (e.month == month && e.day == day) return e;
    }
    return null;
  }
}
