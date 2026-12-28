class SurahMeta {
  const SurahMeta({
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.ayahCount,
    required this.revelationType,
    required this.juz,
  });

  final int number;
  final String arabicName;
  final String englishName;
  final int ayahCount;
  final String revelationType; // 'مكية' or 'مدنية'
  final int juz;

  bool get isMeccan => revelationType == 'مكية';

  /// Formats Surah number using Arabic-Indic numerals or western digits cleanly.
  String get formattedNumber => number.toString();
}

class Ayah {
  const Ayah({
    required this.numberInSurah,
    required this.text,
  });

  final int numberInSurah;
  final String text;

  Map<String, dynamic> toJson() => {
        'n': numberInSurah,
        't': text,
      };

  factory Ayah.fromJson(Map<String, dynamic> json) => Ayah(
        numberInSurah: json['n'] as int,
        text: json['t'] as String,
      );
}

class BookmarkEntry {
  const BookmarkEntry({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.snippet,
    required this.savedAt,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String snippet;
  final DateTime savedAt;

  String get id => '$surahNumber:$ayahNumber';

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
        'snippet': snippet,
        'savedAt': savedAt.toIso8601String(),
      };

  factory BookmarkEntry.fromJson(Map<String, dynamic> json) => BookmarkEntry(
        surahNumber: json['surahNumber'] as int,
        surahName: json['surahName'] as String,
        ayahNumber: json['ayahNumber'] as int,
        snippet: json['snippet'] as String,
        savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class LastReadState {
  const LastReadState({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
  });

  final int surahNumber;
  final String surahName;
  final int ayahNumber;

  Map<String, dynamic> toJson() => {
        'surahNumber': surahNumber,
        'surahName': surahName,
        'ayahNumber': ayahNumber,
      };

  factory LastReadState.fromJson(Map<String, dynamic> json) => LastReadState(
        surahNumber: json['surahNumber'] as int,
        surahName: json['surahName'] as String,
        ayahNumber: json['ayahNumber'] as int,
      );
}
