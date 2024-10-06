import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';

class DictionaryView extends StatelessWidget {
  final DictionaryEntry _entry;
  DictionaryView(this._entry, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextStyle? theme =
        Theme.of(context).textTheme.bodyText2?.copyWith(fontSize: 28);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          children: _createEntry(theme),
        ),
      ),
    );
  }

  List<Widget> _createEntry(TextStyle? theme) {
    bool color = false;
    List<TextSpan> topChildren = [];
    List<TextSpan> botChildren = [];
    for (var i = 0; i < _entry.letters.length; i++) {
      if (_entry.letters[i] != _entry.sounds[i]) {
        color = !color;
        topChildren.add(
          TextSpan(
            text: _entry.letters[i],
            style: theme?.copyWith(
              color: color ? Colors.amber : Colors.redAccent,
            ),
          ),
        );
        botChildren.add(
          TextSpan(
            text: _entry.sounds[i],
            style: theme?.copyWith(
              color: color ? Colors.amber : Colors.redAccent,
            ),
          ),
        );
      } else {
        topChildren.add(TextSpan(text: _entry.letters[i]));
        botChildren.add(TextSpan(text: _entry.sounds[i]));
      }
    }
    topChildren.add(TextSpan(text: "\n"));
    botChildren.add(TextSpan(text: "\n"));

    // populate main spans
    final List<TextSpan> _mainSpans = [
      TextSpan(children: topChildren),
      TextSpan(children: botChildren),
      TextSpan(
          text: _entry.meanings.join("; "),
          style: theme?.copyWith(fontSize: 14)),
    ];

    // create word reading
    final RichText _mainText = RichText(
      textAlign: TextAlign.center,
      textScaleFactor: 1.4,
      text: TextSpan(
        style: theme,
        children: _mainSpans,
      ),
    );

    return [
      _mainText,
      const SizedBox(height: 8),
      ..._entry.kanjis.map((e) => KanjiReadingView(e)).toList()
    ];
  }
}

class KanjiReadingView extends StatelessWidget {
  final KanjiEntry ke;
  const KanjiReadingView(this.ke, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(border: Border(top: BorderSide())),
      child: Row(
        children: [
          Expanded(child: Center(child: Titler(ke.kanji, scale: 1.2))),
          Expanded(
            flex: 7,
            child: Column(
              children: [
                _TextDiv("Def", ke.meanings.join(";  ")),
                SizedBox(height: 5),
                _TextDiv("On", ke.onReading.join(",  ")),
                SizedBox(height: 5),
                _TextDiv("Kun", ke.kunReadings.join(",  ")),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _TextDiv extends StatelessWidget {
  final String type;
  final String text;
  const _TextDiv(this.type, this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(border: Border(bottom: BorderSide())),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
              flex: 2,
              child: Titler(
                type,
                scale: 0.8,
                overflow: TextOverflow.fade,
              )),
          SizedBox(width: 5),
          Expanded(
            flex: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                border: Border(right: BorderSide(), left: BorderSide()),
              ),
              child: Titler(
                text,
                scale: 0.7,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DictionaryEntry {
  final List<String> letters;
  final List<String> sounds;
  final List<String> meanings;
  final List<KanjiEntry> kanjis;
  final double frequency;

  DictionaryEntry(Map<String, Object?> map, {required this.kanjis})
      : this.letters = (map["letters"] as String).split(" "),
        this.sounds = (map["sounds"] as String).split(" "),
        this.meanings = (map["mean"] as String).split("|0|0|"),
        this.frequency = map["freq"] as double;

  @override
  String toString() {
    return "Letters: $letters\nSounds: $sounds\n" +
        "kanjis: \n" +
        kanjis.fold<String>(
          "",
          (previousValue, element) => previousValue + element.toString() + "\n",
        );
  }
}

class KanjiEntry {
  final String kanji;
  final List<String> meanings;
  final List<String> onReading;
  final List<String> kunReadings;

  KanjiEntry(Map<String, Object?> map)
      : this.kanji = map["letter"] as String,
        this.meanings = (map["mean"] as String).split("|0|0|"),
        this.onReading = (map["kon"] as String).split("|0|0|"),
        this.kunReadings = (map["kun"] as String).split("|0|0|");

  @override
  String toString() {
    return "$kanji -- $meanings";
  }
}
