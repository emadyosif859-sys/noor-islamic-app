import '../models/reciter.dart';

/// Famous Quran reciters using reliable MP3Quran CDN servers.
const List<Reciter> famousReciters = [
  Reciter(
    id: 'husary',
    name: 'محمود خليل الحصري',
    style: 'مرتل - حفص عن عاصم',
    country: 'مصر',
    baseUrl: 'https://server13.mp3quran.net/husr/',
  ),
  Reciter(
    id: 'minshawi',
    name: 'محمد صديق المنشاوي',
    style: 'مرتل - حفص عن عاصم',
    country: 'مصر',
    baseUrl: 'https://server10.mp3quran.net/minsh/',
  ),
  Reciter(
    id: 'abdulbasit',
    name: 'عبد الباسط عبد الصمد',
    style: 'مرتل - حفص عن عاصم',
    country: 'مصر',
    baseUrl: 'https://server7.mp3quran.net/basit/',
  ),
  Reciter(
    id: 'afasy',
    name: 'مشاري راشد العفاسي',
    style: 'مرتل - حفص عن عاصم',
    country: 'الكويت',
    baseUrl: 'https://server8.mp3quran.net/afs/',
  ),
  Reciter(
    id: 'muaiqly',
    name: 'ماهر المعيقلي',
    style: 'مرتل - حفص عن عاصم',
    country: 'السعودية',
    baseUrl: 'https://server12.mp3quran.net/maher/',
  ),
  Reciter(
    id: 'sudais',
    name: 'عبد الرحمن السديس',
    style: 'مرتل - حفص عن عاصم',
    country: 'السعودية',
    baseUrl: 'https://server11.mp3quran.net/sds/',
  ),
];

Reciter reciterById(String id) {
  return famousReciters.firstWhere(
    (r) => r.id == id,
    orElse: () => famousReciters.first,
  );
}
