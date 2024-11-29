import 'dart:convert';

import 'package:kanji_browser/utils/file_cabinet.dart';
import 'package:mecab_dart/mecab_dart.dart';

class KanjiEntry {
  final String kanji;
  final List<String> meanings;
  final List<String> onReading;
  final List<String> kunReadings;

  KanjiEntry(Map<String, Object?> map)
      : kanji = map["letter"] as String,
        meanings = (map["mean"] as String).split("|0|0|"),
        onReading = (map["kon"] as String).split("|0|0|"),
        kunReadings = (map["kun"] as String).split("|0|0|");

  Map<String, dynamic> toMap() => {
        "kanji": kanji,
        "meanings": meanings,
        "onReading": onReading,
        "kunReadings": kunReadings,
      };
}

class DictionaryEntry {
  final List<String> letters;
  final List<String> sounds;
  final List<String> meanings;
  final List<KanjiEntry> kanjis;
  final double frequency;

  DictionaryEntry(Map<String, Object?> map, {required this.kanjis})
      : letters = (map["letters"] as String).split(" "),
        sounds = (map["sounds"] as String).split(" "),
        meanings = (map["mean"] as String).split("|0|0|"),
        frequency = map["freq"] as double;

  Map<String, dynamic> toMap() => {
        "letters": letters,
        "sounds": sounds,
        "meanings": meanings,
        "kanjis": kanjis.map((e) => e.toMap()).toList(),
        "frequency": frequency,
      };

  @override
  String toString() => json.encode(toMap());

  static Future<DictionaryEntry> fromTokenNode(TokenNode node) async {
    // vars
    String word = node.surface;
    String baseWord = node.features[node.features.length - 3];
    String baseSound = node.features[node.features.length - 1];

    if (baseWord == "*") baseWord = word;

    // lookup
    Map<String, Object?>? wordMap = await FileCabinet.getEntry(word);

    // lookup failed 1
    wordMap = wordMap ?? await FileCabinet.getEntry(baseWord);

    // either lookup worked
    if (wordMap != null) FileCabinet.visitEntry(wordMap["word"] as String);

    // lookup failed 2
    wordMap = wordMap ??
        {
          "letters": word,
          "sounds": baseSound,
          "mean": "",
          "freq": 0.0,
        };

    // kanji lookups
    List<KanjiEntry> kanjis =
        (await FileCabinet.getKanjiSounds(wordMap["letters"] as String))
            .map((e) => KanjiEntry(e))
            .toList();

    // update Dictionary Entry
    return DictionaryEntry(wordMap, kanjis: kanjis);
  }
}
