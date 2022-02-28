import 'package:shared_preferences/shared_preferences.dart';

class FileCabinet {
  static const String _LHK = "LEVEL_KANA_KEY";
  static const String _LKK = "LEVEL_KANJI_KEY";
  static const String _LHKI = "LEVEL_KANA_KEY_INT";
  static const String _LKKI = "LEVEL_KANJI_KEY_INT";
  static const String _LFKI = "LEVEL_FULL_KEY_INT";
  static const String _DM = "DARKNESS_MODE_KEY";
  final SharedPreferences prefs;

  FileCabinet(this.prefs);

  // bookmarks
  String? readBookmarks() {
    return "LOL";
  }

  void writeBookmarks() async {}

  // level
  /// if kana is true write to kana level else to kanji level
  double readLevelExp(bool kana) {
    return prefs.getDouble(kana ? _LHK : _LKK) ?? 0;
  }

  void writeLevelExp(double exp, bool kana) {
    prefs.setDouble(kana ? _LHK : _LKK, exp);
  }

  double fullLevelExp() {
    double kana = readLevelExp(true);
    double kanji = readLevelExp(false);

    return (kanji + (kana / 3));
  }

  int readLevel(bool kana) {
    return prefs.getInt(kana ? _LHKI : _LKKI) ?? 0;
  }

  int fullLevel() {
    return prefs.getInt(_LFKI) ?? 0;
  }

  void writeLevel(int lvl, bool kana) {
    prefs.setInt(kana ? _LHKI : _LKKI, lvl);
  }

  void writeFullLevel(int lvl) {
    prefs.setInt(_LFKI, lvl);
  }

  // darkmode
  bool readDarkness() {
    return prefs.getBool(_DM) ?? false;
  }

  void writeDarkness(bool dark) {
    prefs.setBool(_DM, dark);
  }
}
