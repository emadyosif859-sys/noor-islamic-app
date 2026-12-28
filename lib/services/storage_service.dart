import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/prayer_times.dart';
import '../models/surah.dart';

class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  static const _kDarkMode = 'noor_dark_mode';
  static const _kCityId = 'noor_city_id';
  static const _kDstEnabled = 'noor_dst_enabled';
  static const _kFontSize = 'noor_quran_font_size';
  static const _kLastRead = 'noor_last_read';
  static const _kBookmarks = 'noor_bookmarks';
  static const _kTasbihTotal = 'noor_tasbih_total';
  static const _kHijriOffset = 'noor_hijri_offset';
  static const _kAdhanPrefix = 'noor_adhan_';

  bool get isDarkMode => _prefs.getBool(_kDarkMode) ?? false;
  Future<void> setDarkMode(bool value) => _prefs.setBool(_kDarkMode, value);

  String get cityId => _prefs.getString(_kCityId) ?? 'cairo';
  Future<void> setCityId(String value) => _prefs.setString(_kCityId, value);

  bool get isDstEnabled => _prefs.getBool(_kDstEnabled) ?? false;
  Future<void> setDstEnabled(bool value) => _prefs.setBool(_kDstEnabled, value);

  double get quranFontSize => _prefs.getDouble(_kFontSize) ?? 26.0;
  Future<void> setQuranFontSize(double value) =>
      _prefs.setDouble(_kFontSize, value);

  int get hijriOffset => _prefs.getInt(_kHijriOffset) ?? 0;
  Future<void> setHijriOffset(int value) => _prefs.setInt(_kHijriOffset, value);

  int get tasbihTotal => _prefs.getInt(_kTasbihTotal) ?? 0;
  Future<void> setTasbihTotal(int value) => _prefs.setInt(_kTasbihTotal, value);

  bool isAdhanEnabled(PrayerType type) =>
      _prefs.getBool('$_kAdhanPrefix${type.name}') ?? type.hasAdhan;
  Future<void> setAdhanEnabled(PrayerType type, bool enabled) =>
      _prefs.setBool('$_kAdhanPrefix${type.name}', enabled);

  LastReadState? get lastRead {
    final raw = _prefs.getString(_kLastRead);
    if (raw == null) return null;
    try {
      return LastReadState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveLastRead(LastReadState state) =>
      _prefs.setString(_kLastRead, jsonEncode(state.toJson()));

  List<BookmarkEntry> get bookmarks {
    final raw = _prefs.getString(_kBookmarks);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => BookmarkEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveBookmarks(List<BookmarkEntry> list) => _prefs.setString(
        _kBookmarks,
        jsonEncode(list.map((b) => b.toJson()).toList()),
      );
}
