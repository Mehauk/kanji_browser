import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/avant_garde/model/deployer.dart';
import 'package:kanji_browser/avant_garde/model/sounds.dart';
import 'package:kanji_browser/avant_garde/navigation/compass.dart';
import 'package:kanji_browser/avant_garde/pages/games/usable_elements.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/pages/site/utils/dictionary_view.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/avant_garde/repository/data_cabinet.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/progress_indicator.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';
import 'package:kanji_browser/config/config.dart';

class KanjiGame extends StatelessWidget {
  const KanjiGame({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: KB.of(context).hasLoadedBasicKanji,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return KanjiGameContent();
        } else {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CenteredCPI(),
              SizedBox(height: 5),
              Write(
                "Initializing\nThe first time may be longer",
                scale: 1.5,
                ta: TextAlign.center,
              ),
            ],
          );
        }
      },
    );
  }
}

class KanjiGameContent extends StatefulWidget {
  const KanjiGameContent({Key? key}) : super(key: key);

  @override
  State<KanjiGameContent> createState() => _KGS();
}

class _KGS extends State<KanjiGameContent> {
  late final Deployer<KanjiModel?> _deployer;

  Future<KanjiModel?> _model = Future.value(null);

  bool isGameMenu = false;
  int? total;
  int? errors;

  // ads
  BannerAd? _bad;

  void _setDeployers() {
    _deployer = Deployer(
      reFill: _getKanjiModels,
      onEmpty: _reset,
    );

    _getNext(null, null);
  }

  void _reset() {
    // reseting from game menu
    if (isGameMenu) {
      total = null;
      errors = null;
    }

    // resetting general
    setState(() => isGameMenu = !isGameMenu);
    if (total != null) KB.showInterAd(context);
  }

  Stream<KanjiModel?> _getKanjiModels() async* {
    List<KanjiModel> _lk =
        await FileCabinet.getVisitedWords(n: DataCabinet.BUFFER_PRACTICE_WORDS);

    // insufficient models
    if (_lk.length < 2) {
      yield null;
    }

    // have models
    else {
      for (KanjiModel _k in _lk) {
        yield _k;
      }
    }
  }

  void _getNext(int? _total, int? _errs) {
    if (_errs != null) errors = (errors ?? 0) + _errs;
    if (_total != null) total = (total ?? 0) + _total;
    _model = _deployer.getNext();
    setState(() {});
  }

  static void getNext(BuildContext context, int _total, int _errors) {
    context.findAncestorStateOfType<_KGS>()!._getNext(_total, _errors);
  }

  void _initAds() {
    _bad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdvertRepository.bannerAdID,
      listener: AdvertRepository.bannerListner,
      request: const AdRequest(),
    )..load();
  }

  @override
  void initState() {
    super.initState();
    _initAds();
    _setDeployers();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        Compass.of(context)?.toggleGame();
        return Future.value(false);
      },
      child: Column(
        children: [
          if (KB.of(context).enableAds)
            SizedBox(height: 50, child: AdWidget(ad: _bad!)),
          Expanded(
            child: FutureBuilder<KanjiModel?>(
              future: _model,
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Titler("ERROR"));
                if (snapshot.connectionState == ConnectionState.done) {
                  // incase of no kanjiModel
                  if (snapshot.data == null) return _NoWordsYet();

                  return isGameMenu
                      ? GameMenu(_reset, errors: errors, total: total)
                      : _FlashCard(snapshot.data!);
                }
                return CenteredCPI();
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _NoWordsYet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            WriteJapanese(
              "You have not learnt any words!",
              ta: TextAlign.center,
              scale: 1.2,
            ),
            SizedBox(height: 24),
            WriteJapanese(
              "To start learning go back to the home page and click on the book icon.",
              ta: TextAlign.center,
            ),
            SizedBox(height: 40),
            Icon(
              Icons.menu_book,
              size: 70,
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashCard extends StatefulWidget {
  final KanjiModel model;
  _FlashCard(this.model);

  @override
  State<_FlashCard> createState() => FCS();
}

class FCS extends State<_FlashCard> {
  /// 0: sounds stage, 1: meanings stage, 2: completed stage
  int stage = 0;
  int index = 0;
  int errors = 0;
  int total = 0;
  bool? correct;
  List<String> pastLetters = [];
  List<Color> colors = [];

  List<List<String>> _lls = [];
  List<String> _ls = [];

  List<KanjiEntry>? _kes;

  Future<void> _getKanjiEntries() async {
    _kes = (await FileCabinet.getKanjiSounds(widget.model.word))
        .map((e) => KanjiEntry(e))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _getKanjiEntries();
    _setLists();
  }

  void _checkAnswer(String answer) async {
    setState(() => correct = (answer == widget.model.sounds[index]));
    pastLetters.add(widget.model.sounds[index]);
    if (!correct!) errors += 1;
    if (correct!) KB.levelUp(context, false, increase: 0.03); // EXP;
    total += 1;

    _incrementIndex();

    await Future.delayed(Duration(milliseconds: correct! ? 300 : 500));
    setState(() => correct = null);
  }

  void _incrementIndex() {
    index += 1;
    if (index >= widget.model.letters.length) {
      setState(() {
        index = 0;
        stage += 1;
      });
    }
  }

  static void checkAnswer(BuildContext context, String answer) {
    FCS stater = context.findAncestorStateOfType<FCS>()!;
    stater._checkAnswer(answer);
  }

  static void checkMean(BuildContext context, List<String> answer) {
    FCS stater = context.findAncestorStateOfType<FCS>()!;
    stater._checkMean(answer);
  }

  void _checkMean(List<String> answer) async {
    setState(() => correct = (answer == widget.model.meanings));

    if (!correct!) errors += 1;
    if (correct!) KB.levelUp(context, false, increase: 0.01); // EXP;
    total += 1;

    await FileCabinet.visitEntry(widget.model.word, visitAdder: errors - 1);

    setState(() {
      stage = 2;
    });

    await Future.delayed(Duration(milliseconds: correct! ? 200 : 500));
    setState(() => correct = null);
  }

  TextSpan _getChildren(ThemeData _themer) {
    List<TextSpan> letters = [];
    List<TextSpan> sounds = [];
    bool color = false;

    for (var i = 0; i < widget.model.letters.length; i++) {
      if (widget.model.letters[i] != widget.model.sounds[i]) {
        color = !color;
        colors.add(color ? Colors.amber : Colors.redAccent);
        letters.add(
          TextSpan(
            text: widget.model.letters[i],
            style: _themer.textTheme.headline1?.copyWith(
              color: color ? Colors.amber : Colors.redAccent,
              fontSize: 35,
            ),
          ),
        );
        sounds.add(
          TextSpan(
            text: (stage < 1)
                ? (pastLetters.length > i)
                    ? pastLetters[i]
                    : "ー" * widget.model.sounds[i].length
                : widget.model.sounds[i],
            style: _themer.textTheme.headline1?.copyWith(
              color: (color ? Colors.amber : Colors.redAccent)
                  .withOpacity((stage > 0)
                      ? 1
                      : (i <= index)
                          ? 1
                          : 0.5),
              fontSize: (i == index && stage == 0) ? 35 : 28,
            ),
          ),
        );
      } else {
        colors.add(_themer.textTheme.headline1!.color!);
        letters.add(TextSpan(
          text: widget.model.letters[i],
          style: _themer.textTheme.headline1?.copyWith(
            fontSize: 35,
          ),
        ));
        sounds.add(TextSpan(
          text: widget.model.sounds[i],
          style: _themer.textTheme.headline1?.copyWith(
            fontSize: 28,
          ),
        ));

        if (index == i) {
          pastLetters.add(widget.model.sounds[i]);
          _incrementIndex();
        }
      }
    }

    _setLists();

    return TextSpan(style: _themer.textTheme.headline1, children: [
      TextSpan(children: letters),
      TextSpan(text: "\n\n"),
      TextSpan(children: sounds),
      TextSpan(text: "\n\n"),
      TextSpan(
        text: widget.model.meanings.join("; "),
        style: (stage < 2)
            ? _themer.textTheme.headline1?.copyWith(color: Colors.transparent)
            : null,
      ),
    ]);
  }

  Widget _setLists() {
    // letters stage
    // get base cases
    _ls = [widget.model.sounds[index], widget.model.sounds[index].jumble()];

    // make unpredictable
    _ls = (Random().nextBool()) ? _ls : _ls.reversed.toList();

    // meanings stage
    if (_lls.isEmpty) {
      print(1);
      // get base cases
      _lls = [
        widget.model.meanings,
        widget.model.fakeMean?.split(KanjiModel.SEPARATOR) ??
            ["Error", "0912344!!!!"],
      ];

      // make unpredictable
      _lls = (Random().nextBool()) ? _lls : _lls.reversed.toList();
    }

    return Text("asdf");
  }

  @override
  Widget build(BuildContext context) {
    print(_ls);
    final ThemeData themer = Theme.of(context);
    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: Configuration.MAX_WIDTH),
        padding: EdgeInsets.all(8),
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: themer.canvasColor,
                  border: (correct == null)
                      ? null
                      : Border.all(
                          width: 5,
                          color: correct! ? Colors.green : Colors.red,
                        ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RichText(
                          textAlign: TextAlign.center,
                          text: _getChildren(themer),
                        ),
                        if (stage == 2) const SizedBox(height: 40),
                        if (stage == 2 && _kes != null)
                          ..._kes!.map((e) => KanjiReadingView(e)).toList(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 5),
            Expanded(
              child: Container(
                child: (correct == null)
                    ? (stage == 0)
                        ? LetterOptionGame(_ls, color: colors[index])
                        : (stage == 1)
                            ? MeanOptionGame(_lls)
                            : _NextButton(
                                context: context,
                                total: total,
                                errors: errors,
                              )
                    : null,
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({
    Key? key,
    required this.context,
    required this.total,
    required this.errors,
  }) : super(key: key);

  final BuildContext context;
  final int total;
  final int errors;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _KGS.getNext(context, total, errors),
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        width: double.infinity,
        height: double.infinity,
        constraints: BoxConstraints(maxWidth: 230),
        decoration: BoxDecoration(
          color: Theme.of(context).canvasColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(child: Text("Next")),
      ),
    );
  }
}

// start: 12353, kanaStart: 12449, end: 12538
extension KanaJumble on String {
  String jumble() {
    String _res = this;
    int i = 0;

    while (_res == this) {
      _res = "";
      i = 0;
      for (String letter in this.split("")) {
        i += 1;
        for (List lis in [_bigH, _smallH, _bigK, _smallK]) {
          if (lis.contains(letter)) {
            _res += lis[Random().nextInt(lis.length)];
            break;
          }
        }
        if (_res.length < i) {
          _res += letter;
        }
      }
    }

    return _res;
  }

  static final List<String> _smallH = [
    'ぁ',
    'ぃ',
    'ぅ',
    'ぇ',
    'ぉ',
    'ゃ',
    'ゅ',
    'ょ',
    'ゎ',
  ];

  static final List<String> _smallK = [
    'ァ',
    'ィ',
    'ゥ',
    'ェ',
    'ォ',
    'ャ',
    'ュ',
    'ョ',
    'ヮ',
  ];

  static final List<String> _bigK = [
    'ア',
    'イ',
    'ウ',
    'エ',
    'オ',
    'カ',
    'ガ',
    'キ',
    'ギ',
    'ク',
    'グ',
    'ケ',
    'ゲ',
    'コ',
    'ゴ',
    'サ',
    'ザ',
    'シ',
    'ジ',
    'ス',
    'ズ',
    'セ',
    'ゼ',
    'ソ',
    'ゾ',
    'タ',
    'ダ',
    'チ',
    'ヂ',
    'ツ',
    'ヅ',
    'テ',
    'デ',
    'ト',
    'ド',
    'ナ',
    'ニ',
    'ヌ',
    'ネ',
    'ノ',
    'ハ',
    'バ',
    'パ',
    'ヒ',
    'ビ',
    'ピ',
    'フ',
    'ブ',
    'プ',
    'ヘ',
    'ベ',
    'ペ',
    'ホ',
    'ボ',
    'ポ',
    'マ',
    'ミ',
    'ム',
    'メ',
    'モ',
    'ヤ',
    'ユ',
    'ヨ',
    'ラ',
    'リ',
    'ル',
    'レ',
    'ロ',
    'ワ',
    'ヲ',
    // 'ン',
  ];

  static final List<String> _bigH = [
    'あ',
    'い',
    'う',
    'え',
    'お',
    'か',
    'が',
    'き',
    'ぎ',
    'く',
    'ぐ',
    'け',
    'げ',
    'こ',
    'ご',
    'さ',
    'ざ',
    'し',
    'じ',
    'す',
    'ず',
    'せ',
    'ぜ',
    'そ',
    'ぞ',
    'た',
    'だ',
    'ち',
    'ぢ',
    'つ',
    'づ',
    'て',
    'で',
    'と',
    'ど',
    'な',
    'に',
    'ぬ',
    'ね',
    'の',
    'は',
    'ば',
    'ぱ',
    'ひ',
    'び',
    'ぴ',
    'ふ',
    'ぶ',
    'ぷ',
    'へ',
    'べ',
    'ぺ',
    'ほ',
    'ぼ',
    'ぽ',
    'ま',
    'み',
    'む',
    'め',
    'も',
    'や',
    'ゆ',
    'よ',
    'ら',
    'り',
    'る',
    'れ',
    'ろ',
    'わ',
    'ゐ',
    'を',
    // 'ん',
  ];
}
