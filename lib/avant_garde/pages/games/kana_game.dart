import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/avant_garde/model/deployer.dart';
import 'package:kanji_browser/avant_garde/model/sounds.dart';
import 'package:kanji_browser/avant_garde/navigation/compass.dart';
import 'package:kanji_browser/avant_garde/pages/games/usable_elements.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/avant_garde/repository/data_cabinet.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/progress_indicator.dart';

class KanaGame extends StatefulWidget {
  const KanaGame({super.key});

  @override
  State<KanaGame> createState() => _KanaGameState();
}

class _KanaGameState extends State<KanaGame> {
  late final Future<bool> _hasLoadedDB;

  Future<bool> _buildDB() async {
    await FileCabinet.buildKanaDB();

    while (await FileCabinet.getMaxSounds() < 215) {
      await FileCabinet.buildKanaDB(rebuild: true);
    }

    return true;
  }

  @override
  void initState() {
    _hasLoadedDB = _buildDB();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _hasLoadedDB,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          return KanaGameContent();
        } else {
          return CenteredCPI();
        }
      },
    );
  }
}

class KanaGameContent extends StatefulWidget {
  const KanaGameContent({Key? key}) : super(key: key);

  @override
  State<KanaGameContent> createState() => KanaGameState();
}

class KanaGameState extends State<KanaGameContent> {
  late final Deployer<KanaModel> teachingDeployer;
  late final Deployer<KanaModel> practicingDeployer;

  KanaGameType _type = KanaGameType.teachHira;
  int _lastTaught = 0;
  bool _testingKata = false;

  bool? _correctAnswer;

  Future<KanaModel> currentKana = Future.error(NotErrorJustLoading());

  Future<KanaModel>? _tsuModel;
  bool _shownTsuDialog = false;

  bool isGameMenu = false;

  // practice vars
  int? errors;
  int? total;

  // ads
  BannerAd? _bad;

  // Setters
  void _setLastTaught() =>
      _lastTaught = KB.getDataCabin(context).readKanaTaught();

  void _setDeployers() {
    teachingDeployer = Deployer(
      reFill: _getKanaModelsForTeaching,
      onEmpty: _switchToPracticeBreak,
    );

    practicingDeployer = Deployer(
      reFill: _getKanaModelsForPractice,
      onEmpty: _setGameType,
    );
  }

  void _setGameType({KanaGameType? override}) async {
    KanaGameType _t = KanaGameType.practice;

    // Learnt Kana
    if (_lastTaught < 0 || _lastTaught >= DataCabinet.TOTAL_SOUNDS * 2) {
      _t = KanaGameType.practice;
    }

    // Learning Hiragana
    else if (_lastTaught < DataCabinet.TOTAL_SOUNDS) {
      _t = KanaGameType.teachHira;
    }

    // Learning Katakana
    else if (_lastTaught < DataCabinet.TOTAL_SOUNDS * 2) {
      _t = KanaGameType.teachKata;
    }

    _t = override ?? _t;

    if (_t != KanaGameType.practice) {
      await teachingDeployer.populateStream();
      _getNextKanaModelForTeaching(false);
    } else {
      await practicingDeployer.populateStream();
      _getNextKanaModelForPractice(false);
    }

    if (total != null) {
      isGameMenu = true;
    }

    setState(() => _type = _t);
  }

  // Methods for skipping teaching
  void _skipTeaching() async {
    await teachingDeployer.populateStream();
    _getNextKanaModelForTeaching(false);
    _lastTaught = -1;
    _setGameType();

    KB.getDataCabin(context).writeSkippedTeaching(true);
  }

  _showSkippedTeachingDialog() {
    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) => showDialog(
        barrierDismissible: false,
        context: context,
        builder: (context) => SkipDialog(_skipTeaching),
      ),
    );
  }

  // _______________Methods to be used by children_______________

  static KanaGameState _of(BuildContext context) =>
      context.findAncestorStateOfType<KanaGameState>()!;

  static void teachNextCard(BuildContext context) =>
      _of(context)._getNextKanaModelForTeaching(true);

  static void answerChosen(BuildContext context, KanaModel model) =>
      _of(context)._checkAnswer(model);

  void _checkAnswer(KanaModel model) async {
    // Check answer
    final KanaModel _cK = await currentKana;
    final bool _gotCorrect = model == _cK;

    total = (total ?? 0) + 1;
    if (_gotCorrect)
      KB.levelUp(context, true, increase: 0.05); // EXP
    else
      errors = (errors ?? 0) + 1;

    setState(() => _correctAnswer = _gotCorrect);

    // Update db
    FileCabinet.updateDifficulty(_gotCorrect, _cK);

    // Progress
    await Future.delayed(Duration(milliseconds: _gotCorrect ? 300 : 500));
    _testingKata = Random().nextBool();
    _tsuModel = null;
    _correctAnswer = null;
    _getNextKanaModelForPractice();
  }
  // ____________________________________________________________

  // reFill method for teaching Deployer
  Stream<KanaModel> _getKanaModelsForTeaching() async* {
    List<KanaModel> _lk = await FileCabinet.getSoundsToTeach(
      lastTaught: (_lastTaught < DataCabinet.TOTAL_SOUNDS)
          ? _lastTaught
          : _lastTaught - DataCabinet.TOTAL_SOUNDS,
      n: DataCabinet.BUFFER_TAUGHT_KANA,
    );

    for (KanaModel km in _lk) {
      yield km;
    }
  }

  void _switchToPracticeBreak() async {
    _setGameType(override: KanaGameType.practice);
  }

  // reFill method for practicing Deployer
  Stream<KanaModel> _getKanaModelsForPractice() async* {
    List<KanaModel> _lk = await FileCabinet.getSoundsToPractice(
      lastTaught: _lastTaught,
      n: DataCabinet.BUFFER_PRACTICE_KANA,
    );

    for (KanaModel km in _lk) {
      yield km;
    }
  }

  // Progression
  void _getNextKanaModelForTeaching(bool shouldProgress) {
    setState(() {
      currentKana = teachingDeployer.getNext();
    });
    if (shouldProgress) _lastTaught += 1;
  }

  void _getNextKanaModelForPractice([bool update = true]) {
    currentKana = practicingDeployer.getNext();
    if (update) setState(() {});
  }

  // Misc
  Color _getFlashColor() {
    Color _color = Colors.transparent;
    if (_correctAnswer == true) _color = Colors.green;
    if (_correctAnswer == false) _color = Colors.red;

    return _color;
  }

  // Chiisai-Tsu methods
  void _showTsuDialog() {
    if (!_shownTsuDialog)
      WidgetsBinding.instance.addPostFrameCallback(
        (timeStamp) => showDialog(
          barrierDismissible: true,
          context: context,
          builder: (context) => TsuDialog(),
        ),
      );

    _shownTsuDialog = true;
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
    // resets
    // KB.getDataCabin(context).resetSkippedTeaching();
    // KB.getDataCabin(context).resetExp();

    bool? _skippedTeaching = KB.getDataCabin(context).readSkippedTeaching();

    if (_skippedTeaching == true) _skipTeaching();

    super.initState();

    _initAds();

    _setLastTaught();

    _setDeployers();

    _setGameType();

    if (_skippedTeaching == null) _showSkippedTeachingDialog();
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
            child: Stack(
              children: [
                FutureBuilder<KanaModel>(
                  future: currentKana,
                  builder: (context, snapshot) {
                    if (snapshot.hasData) {
                      // chiisai-tsu anomally
                      if (snapshot.data!.sound == "**") {
                        if (_type == KanaGameType.teachHira) _showTsuDialog();
                        _tsuModel = _tsuModel ?? FileCabinet.getTsuModel();
                        currentKana = _tsuModel!;
                        return FutureBuilder<KanaModel>(
                          future: _tsuModel,
                          builder: (context, snapshot2) {
                            if (snapshot2.hasData) {
                              return GameCardWithOptions(
                                flashColor: _getFlashColor(),
                                model: snapshot2.data!,
                                lastTaught: _lastTaught,
                                correctAnswer: _correctAnswer,
                                testingKata: _testingKata,
                                type: _type,
                                isTsu: true,
                              );
                            } else {
                              return CenteredCPI();
                            }
                          },
                        );
                      } else {
                        _tsuModel = null;
                      }

                      // normally
                      return GameCardWithOptions(
                        flashColor: _getFlashColor(),
                        type: _type,
                        model: snapshot.data!,
                        lastTaught: _lastTaught,
                        correctAnswer: _correctAnswer,
                        testingKata: _testingKata,
                        isTsu: false,
                      );
                    } else {
                      return CenteredCPI();
                    }
                  },
                ),

                // Game Menu
                if (isGameMenu)
                  Container(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    child: GameMenu(
                      () {
                        setState(() => isGameMenu = false);
                        errors = null;
                        total = null;
                        KB.showInterAd(context);
                      },
                      errors: errors,
                      total: total,
                      resumable: _lastTaught >= 0 &&
                          _lastTaught < DataCabinet.TOTAL_SOUNDS * 2,
                    ),
                  )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
