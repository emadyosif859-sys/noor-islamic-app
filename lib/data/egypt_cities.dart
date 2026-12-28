import '../models/prayer_times.dart';

/// Major Egyptian cities with geographic coordinates.
/// Base offset is UTC+2 (Egypt Standard Time). Users can toggle +1h DST in app settings.
const List<CityLocation> egyptCities = [
  CityLocation(
    id: 'cairo',
    arabicName: 'القاهرة',
    latitude: 30.0444,
    longitude: 31.2357,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'giza',
    arabicName: 'الجيزة',
    latitude: 30.0131,
    longitude: 31.2089,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'alexandria',
    arabicName: 'الإسكندرية',
    latitude: 31.2001,
    longitude: 29.9187,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'mansoura',
    arabicName: 'المنصورة',
    latitude: 31.0409,
    longitude: 31.3785,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'tanta',
    arabicName: 'طنطا',
    latitude: 30.7865,
    longitude: 31.0004,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'zagazig',
    arabicName: 'الزقازيق',
    latitude: 30.5877,
    longitude: 31.5020,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'port_said',
    arabicName: 'بورسعيد',
    latitude: 31.2653,
    longitude: 32.3019,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'ismailia',
    arabicName: 'الإسماعيلية',
    latitude: 30.5965,
    longitude: 32.2715,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'suez',
    arabicName: 'السويس',
    latitude: 29.9668,
    longitude: 32.5498,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'fayoum',
    arabicName: 'الفيوم',
    latitude: 29.3084,
    longitude: 30.8428,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'minya',
    arabicName: 'المنيا',
    latitude: 28.0871,
    longitude: 30.7618,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'asyut',
    arabicName: 'أسيوط',
    latitude: 27.1783,
    longitude: 31.1859,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'sohag',
    arabicName: 'سوهاج',
    latitude: 26.5569,
    longitude: 31.6948,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'luxor',
    arabicName: 'الأقصر',
    latitude: 25.6872,
    longitude: 32.6396,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'aswan',
    arabicName: 'أسوان',
    latitude: 24.0889,
    longitude: 32.8998,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'hurghada',
    arabicName: 'الغردقة',
    latitude: 27.2579,
    longitude: 33.8116,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'sharm',
    arabicName: 'شرم الشيخ',
    latitude: 27.9158,
    longitude: 34.3299,
    timeZoneOffsetHours: 2.0,
  ),
  CityLocation(
    id: 'matrouh',
    arabicName: 'مرسى مطروح',
    latitude: 31.3543,
    longitude: 27.2373,
    timeZoneOffsetHours: 2.0,
  ),
];

CityLocation cityById(String id) {
  return egyptCities.firstWhere(
    (c) => c.id == id,
    orElse: () => egyptCities.first,
  );
}
