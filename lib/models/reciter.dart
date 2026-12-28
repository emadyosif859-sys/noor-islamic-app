class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.style,
    required this.country,
    required this.baseUrl,
  });

  final String id;
  final String name;
  final String style;
  final String country;

  /// Base URL on MP3Quran CDN ending with `/`, e.g. `https://server8.mp3quran.net/afs/`.
  final String baseUrl;

  String surahUrl(int surahNumber) {
    final padded = surahNumber.toString().padLeft(3, '0');
    return '$baseUrl$padded.mp3';
  }
}
