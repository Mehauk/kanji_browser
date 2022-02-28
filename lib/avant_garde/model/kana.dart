class KanaModel {
  final String katakana;
  final String hiragana;
  final String sound;

  late int difficulty;

  KanaModel(this.katakana, this.hiragana, this.sound) {
    difficulty = katakana.length;
  }
}
