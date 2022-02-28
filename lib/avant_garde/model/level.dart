class LevelModel {
  static double getKanaLevelExp(int lvl) {
    return lvl * 50 + 100;
  }

  static double getKanjiLevelExp(int lvl) {
    return lvl * 100 + 100;
  }

  static double getTotalLevelExp(int lvl) {
    return lvl * 120 + 200;
  }
}
