class LevelModel {
  static const int UNLOCK_LEVEL = 3;

  static const int MAX_LEVEL = 45;
  static const int MAX_KANA_LEVEL = 25;
  static const int MAX_KANJI_LEVEL = 50;

  static double getKanaLevelExp(int lvl) {
    return lvl * 100 + 100;
  }

  static double getKanjiLevelExp(int lvl) {
    return lvl * 150 + 100;
  }

  static double getTotalLevelExp(int lvl) {
    return lvl * lvl * 225 + 200;
  }
}
