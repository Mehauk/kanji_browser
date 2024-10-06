import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:kanji_browser/avant_garde/model/sounds.dart';
import 'package:kanji_browser/avant_garde/pages/games/kana_game.dart';
import 'package:kanji_browser/avant_garde/pages/games/kanji_game.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/remove_ads.dart';
import 'package:kanji_browser/config/theme_getter.dart';
import 'package:kanji_browser/avant_garde/repository/data_cabinet.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/progress_indicator.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';

enum KanaGameType { teachHira, teachKata, practice }

class GameCardWithOptions extends StatelessWidget {
  final Color flashColor;
  final KanaGameType type;
  final KanaModel model;

  final int lastTaught;

  final bool? correctAnswer;

  final bool testingKata;
  final bool isTsu;

  const GameCardWithOptions({
    super.key,
    required this.flashColor,
    required this.type,
    required this.model,
    required this.lastTaught,
    required this.correctAnswer,
    required this.testingKata,
    required this.isTsu,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 5,
          child: (type != KanaGameType.practice) ? null : TimeBar(),
        ),
        Flexible(
          flex: type == KanaGameType.practice ? 3 : 5,
          child: GameCard(
            kanaModel: model,
            color: flashColor,
            type: type,
            lastTaught: lastTaught,
            correctAnswer: correctAnswer,
            testingKata: testingKata,
          ),
        ),
        Flexible(
          flex: 1,
          child: (correctAnswer == null)
              ? ChoiceButtons(
                  model: model,
                  isTsu: isTsu,
                  type: type,
                )
              : Container(),
        )
      ],
    );
  }
}

// NOT YET IMPLEMENTED
class TimeBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}

class ChoiceButtons extends StatelessWidget {
  final KanaModel model;
  final KanaGameType type;
  final bool isTsu;

  late final Future<List<KanaModel>> choices;

  ChoiceButtons(
      {Key? key, required this.model, required this.type, required this.isTsu})
      : super(key: key) {
    this.choices = isTsu ? _getOtherTsuModels() : _getOtherKanaModels();
  }

  Future<List<KanaModel>> _getOtherKanaModels() async {
    List<KanaModel> _listK = await FileCabinet.getExtraKanaModels(
      current: Future.value(model),
    );

    _listK.insert(Random().nextInt(_listK.length), _listK.last);
    _listK.removeLast();

    return _listK;
  }

  Future<List<KanaModel>> _getOtherTsuModels() async {
    List<KanaModel> _listK = [];

    for (var i = 0; i < 2; i++) {
      _listK.add(await FileCabinet.getTsuModel(
        changeOrd: true,
      ));
    }

    _listK.insert(Random().nextInt(_listK.length), model);

    return _listK;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(15, 0, 15, 8),
      child: Container(
        constraints: BoxConstraints(maxWidth: 500),
        child: (type != KanaGameType.practice)
            ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ButtonCard(
                    child: Write("Next"),
                    onPressed: () => KanaGameState.teachNextCard(context),
                  ),
                ],
              )
            : FutureBuilder<List<KanaModel>>(
                future: choices,
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ...(snapshot.data!
                            .map(
                              (model) => ButtonCard(
                                onPressed: () => KanaGameState.answerChosen(
                                  context,
                                  model,
                                ),
                                child: WriteJapanese(
                                  model.sound?.toUpperCase(),
                                  scale: 1.3,
                                ),
                              ),
                            )
                            .toList()),
                      ],
                    );
                  } else {
                    return CenteredCPI();
                  }
                },
              ),
      ),
    );
  }
}

class ButtonCard extends StatelessWidget {
  final Widget child;
  final void Function() onPressed;

  const ButtonCard({required this.child, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);
    return Flexible(
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          margin: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          width: double.infinity,
          height: double.infinity,
          constraints: BoxConstraints(maxWidth: 230),
          decoration: BoxDecoration(
            color: themer.canvasColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

enum GameCardObscurity { sound, kata, hira }

class GameCard extends StatelessWidget {
  final KanaModel kanaModel;
  final Color color;
  final int lastTaught;
  final KanaGameType type;
  final bool? correctAnswer;
  final bool testingKata;

  GameCard({
    super.key,
    required this.kanaModel,
    required this.color,
    required this.lastTaught,
    required this.type,
    required this.correctAnswer,
    required this.testingKata,
  });

  void talk() async {
    final FlutterTts flutterTts = FlutterTts();

    final double volume = 1;
    final double pitch = 1;
    final double rate = 0.1;

    await flutterTts.awaitSpeakCompletion(true);

    await flutterTts.getDefaultEngine;

    flutterTts.setLanguage("ja-JP");

    await flutterTts.setVolume(volume);
    await flutterTts.setSpeechRate(rate);
    await flutterTts.setPitch(pitch);

    await flutterTts.speak(kanaModel.hiragana!);
    flutterTts.stop();
  }

  List<GameCardObscurity> _determineObscurities() {
    List<GameCardObscurity> _obs = [];

    // Hide Kata when learning Hira
    if (type == KanaGameType.teachHira) {
      _obs.add(GameCardObscurity.kata);
    }

    // Hide Hira when learning Kata
    else if (type == KanaGameType.teachKata) {
      _obs.add(GameCardObscurity.hira);
    }

    // Practice rules
    else if (type == KanaGameType.practice) {
      if (correctAnswer == null) _obs.add(GameCardObscurity.sound);

      // Started learning Kata but testing one that you dont know
      if (kanaModel.ord >= lastTaught - DataCabinet.TOTAL_SOUNDS &&
          lastTaught >= 0) {
        _obs.add(GameCardObscurity.kata);
      }

      // Choose between hiding hira or kata (not both)
      else {
        _obs.add(
          testingKata ? GameCardObscurity.hira : GameCardObscurity.kata,
        );
      }
    }
    return _obs;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themer = ThemeProvider.get(context);
    final List<GameCardObscurity> obscurities = _determineObscurities();

    final _kanaModel = kanaModel.copywith(
      (obscurities.contains(GameCardObscurity.hira))
          ? null
          : kanaModel.hiragana,
      (obscurities.contains(GameCardObscurity.kata))
          ? null
          : kanaModel.katakana,
      (obscurities.contains(GameCardObscurity.sound))
          ? null
          : kanaModel.sound, //
    );

    return Center(
      child: Container(
        margin: EdgeInsets.fromLTRB(30, 0, 30, 16),
        constraints: BoxConstraints(maxWidth: 500),
        decoration: BoxDecoration(
          color: themer.canvasColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 5),
        ),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // kana mapping
            ..._kanaModel.map((e) {
              final bool _isEng = (e == kanaModel.sound?.toUpperCase());
              return WriteJapanese(
                e,
                scale: _isEng ? 3 : 4,
                wrap: false,
                overFlow: TextOverflow.visible,
              );
            }).toList(),

            // sound button
            if (!obscurities.contains(GameCardObscurity.sound))
              TextButton(onPressed: talk, child: Icon(Icons.volume_up)),
          ]),
        ),
      ),
    );
  }
}

class SkipDialog extends StatelessWidget {
  final void Function() _callback;

  const SkipDialog(this._callback);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);

    return Dialog(
      backgroundColor: themer.bottomAppBarColor,
      child: Container(
        constraints: BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(15.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 10),
            Text(
              "If you can already read Hiragana and Katakana you can skip the learning phase.",
              textScaleFactor: 1,
              textAlign: TextAlign.center,
              style: themer.textTheme.headline1!.copyWith(fontSize: 18),
            ),
            SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: () {
                    _callback();
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    child: Text(
                      "SKIP",
                      style: themer.textTheme.headline1!.copyWith(
                        fontSize: 16,
                        color: themer.cardColor,
                      ),
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    child: Text(
                      "I want to learn",
                      style: themer.textTheme.headline1!.copyWith(
                        fontSize: 16,
                        color: themer.colorScheme.onSecondary,
                      ),
                    ),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class TsuDialog extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);

    return Dialog(
      backgroundColor: themer.bottomAppBarColor,
      child: Container(
        constraints: BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(20.0),
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
              style: themer.textTheme.headline1!.copyWith(fontSize: 18),
              children: [
                TextSpan(
                  text: "Special Lesson!\n\n",
                  style: themer.textTheme.headline1!.copyWith(fontSize: 20),
                ),
                TextSpan(text: "Double Consonants\n\n"),
                TextSpan(text: "HIPPO\n"),
                TextSpan(text: "HI    "),
                TextSpan(
                  text: "P",
                  style: themer.textTheme.headline1!
                      .copyWith(fontSize: 18, color: Colors.amber),
                ),
                TextSpan(text: "    PO\n"),
                TextSpan(text: "ひ    "),
                TextSpan(
                  text: "っ",
                  style: themer.textTheme.headline1!
                      .copyWith(fontSize: 18, color: Colors.amber),
                ),
                TextSpan(text: "    ぽ\n\n"),
                TextSpan(text: "KITTEN\n"),
                TextSpan(text: "KI    "),
                TextSpan(
                  text: "T",
                  style: themer.textTheme.headline1!
                      .copyWith(fontSize: 18, color: Colors.amber),
                ),
                TextSpan(text: "    TEN\n"),
                TextSpan(text: "き    "),
                TextSpan(
                  text: "っ",
                  style: themer.textTheme.headline1!
                      .copyWith(fontSize: 18, color: Colors.amber),
                ),
                TextSpan(text: "    てん\n"),
              ]),
        ),
      ),
    );
  }
}

class LetterOptionGame extends StatelessWidget {
  final List<String> options;
  final Color color;
  const LetterOptionGame(this.options, {super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: options
            .map((e) => ButtonCard(
                onPressed: () => FCS.checkAnswer(context, e),
                child: Titler(
                  e,
                  color: color,
                )))
            .toList(),
      ),
    );
  }
}

class MeanOptionGame extends StatelessWidget {
  final List<List<String>> options;
  const MeanOptionGame(this.options, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: options.map((e) => _MeaningCard(option: e)).toList(),
    );
  }
}

class _MeaningCard extends StatelessWidget {
  const _MeaningCard({
    Key? key,
    required this.option,
  }) : super(key: key);

  final List<String> option;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          width: double.maxFinite,
          decoration: BoxDecoration(
              color: Theme.of(context).canvasColor,
              borderRadius: BorderRadius.circular(16)),
          child: Center(
            child: WriteJapanese(
              option.join("; "),
              scale: 1.5,
              wrap: false,
              overFlow: TextOverflow.fade,
            ),
          ),
        ),
        onTap: () => FCS.checkMean(context, option),
      ),
    );
  }
}

class GameMenu extends StatelessWidget {
  final void Function() reset;
  final int? errors;
  final int? total;
  final bool resumable;

  const GameMenu(this.reset,
      {Key? key, this.errors, this.total, this.resumable = false})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (total != null)
                  WriteJapanese(
                    "Score: ${(total ?? 0) - (errors ?? 0)}/$total",
                    scale: 2,
                  ),
                SizedBox(height: 5),
                if (total != null)
                  Titler(
                      "${(((total ?? 0) - (errors ?? 0)) * 10000 ~/ (total ?? 0)) / 100}%"),
                SizedBox(height: 25),
                Heading(
                    (total == null)
                        ? "PLAY"
                        : (resumable)
                            ? "Continue"
                            : "PLAY AGAIN",
                    onTap: reset),
              ],
            ),
          ),
        ),
        // DisableAds Button
        if (KB.of(context).enableAds)
          Container(
            alignment: Alignment.bottomCenter,
            padding: const EdgeInsets.only(bottom: 10),
            child: const RemoveAds(),
          )
      ],
    );
  }
}
