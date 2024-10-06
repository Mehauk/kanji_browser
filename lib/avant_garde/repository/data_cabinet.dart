import 'dart:math';

import 'package:kanji_browser/avant_garde/model/level.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DataCabinet {
  static const String _LHK = "LEVEL_KANA_KEY";
  static const String _LKK = "LEVEL_KANJI_KEY";
  static const String _LHKI = "LEVEL_KANA_KEY_INT";
  static const String _LKKI = "LEVEL_KANJI_KEY_INT";
  static const String _LFKI = "LEVEL_FULL_KEY_INT";
  static const String _DM = "DARKNESS_MODE_KEY";
  static const String _KT = "KANA_TAUGHT";
  static const String _ST = "SKIP_TEACH";

  // TODO Pick better buffers
  static const int BUFFER_TAUGHT_KANA = 5;
  static const int BUFFER_PRACTICE_KANA = 15;
  static const int BUFFER_PRACTICE_WORDS = 10;
  static const int TOTAL_SOUNDS = 215;

  final SharedPreferences prefs;

  DataCabinet(this.prefs);

  void writeBookmarks() async {}
  // ____________________________________SECTION____________________________________
  // LEVEL
  /// if kana is true write to kana level else to kanji level
  double readLevelExp(bool kana) {
    return prefs.getDouble(kana ? _LHK : _LKK) ?? 0;
  }

  void writeLevelExp(double exp, bool kana) {
    if (kana) {
      if (exp > LevelModel.MAX_KANA_LEVEL.toDouble())
        exp = LevelModel.MAX_KANA_LEVEL.toDouble();
    } else {
      if (exp > LevelModel.MAX_KANJI_LEVEL.toDouble())
        exp = LevelModel.MAX_KANJI_LEVEL.toDouble();
    }
    prefs.setDouble(kana ? _LHK : _LKK, exp);
  }

  double fullLevelExp() {
    final double total;

    final double kana = readLevelExp(true);
    final double kanji = readLevelExp(false);

    total = (pow(kanji + 1, 0.9) + pow(kana + 1, 0.8) - 2).toDouble();
    return (total > LevelModel.MAX_LEVEL.toDouble())
        ? LevelModel.MAX_LEVEL.toDouble()
        : total;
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

  void levelUpExp(bool kana, {double increase = 0.20}) {
    double exp = readLevelExp(kana);
    exp += increase;
    writeLevelExp(exp, kana);
  }

  void resetExp() {
    writeLevelExp(0, true);
    writeLevelExp(0, false);
    writeLevel(0, true);
    writeLevel(0, false);
    writeFullLevel(0);
  }

  // ____________________________________SECTION____________________________________
  // THEMEMODE
  bool readDarkness() {
    return prefs.getBool(_DM) ?? true;
  }

  void writeDarkness(bool dark) {
    prefs.setBool(_DM, dark);
  }

  // ____________________________________SECTION____________________________________
  // TEACHING
  int readKanaTaught() {
    return prefs.getInt(_KT) ?? 0;
  }

  void writeKanaTaught(int value) {
    prefs.setInt(_KT, value);
  }

  bool? readSkippedTeaching() {
    return prefs.getBool(_ST);
  }

  void writeSkippedTeaching(bool value) {
    prefs.setBool(_ST, value);
    if (value) prefs.setInt(_KT, -1);
  }

  void resetSkippedTeaching() {
    prefs.remove(_ST);
    prefs.remove(_KT);
  }

  // ____________________________________SECTION____________________________________
  // SITEREADER
  static const String CURL = "lastUrl";
  String? getLastUrl() {
    return prefs.getString(CURL);
  }

  void setLastUrl(String url) {
    prefs.setString(CURL, url);
  }

  static const String FTS = "FTS";
  bool getFirstTimeSite() {
    final bool ft = prefs.getBool(FTS) ?? true;
    prefs.setBool(FTS, false);
    return ft;
  }

  static const String FTR = "FTR";
  bool getFirstTimeReader() {
    final bool ft = prefs.getBool(FTR) ?? true;
    prefs.setBool(FTR, false);
    return ft;
  }

  static const String KRS = "offSet";
  void setOffset(double offset) => prefs.setDouble(KRS, offset);
  double? getOffset() => prefs.getDouble(KRS);
}
