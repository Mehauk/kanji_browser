import 'dart:async';

import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/model/level.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/config/theme_getter.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';

class PlayButton extends StatelessWidget {
  final Function()? onpressed;
  final String text;
  final String text2;
  const PlayButton(this.text, this.text2, {Key? key, this.onpressed})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);
    return TextButton(
      onPressed: onpressed,
      child: Container(
        child: Column(
          children: [
            SizedBox(height: 15),
            Center(
                child: Write(
              text,
              scale: 1.4,
            )),
            SizedBox(height: 7),
            Center(
                child: WriteJapanese(
              text2,
              scale: 2,
              overFlow: TextOverflow.fade,
              wrap: false,
            )),
            SizedBox(height: 7),
            ExpBarAnimated(
              themer.colorScheme.secondary,
              themer.colorScheme.onSecondary,
              themer.colorScheme.secondaryContainer,
              text: text2,
            ),
          ],
        ),
      ),
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(themer.canvasColor),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.0),
          ),
        ),
      ),
    );
  }
}

class DisabledPlayButton extends StatelessWidget {
  final int level;

  const DisabledPlayButton({Key? key, required this.level}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);
    return TextButton(
      onPressed: null,
      child: Container(
        child: Column(
          children: [
            SizedBox(height: 15),
            Center(
                child: Write(
              "Unlock at level $level",
              scale: 1.4,
            )),
            SizedBox(height: 7),
            Center(
                child: WriteJapanese(
              "REPLACE WITH ICON",
              scale: 2,
              overFlow: TextOverflow.fade,
              wrap: false,
            )),
            SizedBox(height: 70),
          ],
        ),
      ),
      style: ButtonStyle(
        backgroundColor: MaterialStateProperty.all(themer.canvasColor),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18.0),
          ),
        ),
      ),
    );
  }
}

class ExpBarAnimated extends StatefulWidget {
  final String text;
  final Color emptyColor;
  final Color fillColor;
  final Color animateColor;
  ExpBarAnimated(
    this.emptyColor,
    this.fillColor,
    this.animateColor, {
    required this.text,
    Key? key,
  }) : super(key: key);

  @override
  State<ExpBarAnimated> createState() => _ExpBarAnimatedState();
}

class _ExpBarAnimatedState extends State<ExpBarAnimated> {
  int duration = 500;
  Timer? timer;
  int step = 0;
  int lvl = 0;
  int oldLevel = 0;
  double _width = 0;
  double _maxWidth = 0;
  int expMax = 0;
  int expCurrent = 0;

  late final bool _isKanaNotKanji;

  void updateWidth() async {
    if (oldLevel == lvl) {
      duration = 500;
      setState(() => _width = _maxWidth);
    } else {
      oldLevel == 200;
      setState(() => _width = 1);
      await Future.delayed(Duration(milliseconds: duration));
      oldLevel = lvl;
      calculateExps();
      setState(() => _width = 0);
    }
  }

  void caclulatLevel(BuildContext context) {
    double _levelTotal = KB.of(context).cabinet.readLevelExp(
          _isKanaNotKanji,
        );

    oldLevel = KB.of(context).cabinet.readLevel(
          _isKanaNotKanji,
        );

    lvl = _levelTotal.toInt();

    _maxWidth = _levelTotal - lvl;
    calculateExps();
  }

  void calculateExps() {
    expMax = LevelModel.getTotalLevelExp(oldLevel).toInt();
    expCurrent = (oldLevel == lvl) ? (expMax * _maxWidth).toInt() : expMax;
  }

  @override
  void initState() {
    _isKanaNotKanji = (widget.text == "ひらがな - カタカナ"); // only
    caclulatLevel(context);
    if (oldLevel == lvl) {
      _width = _maxWidth;
    } else {
      timer = Timer.periodic(Duration(milliseconds: duration * 3), (timer) {
        if (oldLevel >= lvl) {
          timer.cancel();
          updateWidth();
          KB.of(context).cabinet.writeLevel(
                lvl,
                _isKanaNotKanji,
              );
          KB.of(context).cabinet.writeLevelExp(
                lvl + _maxWidth,
                _isKanaNotKanji,
              );
        } else {
          updateWidth();
        }
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool _isMax = _isKanaNotKanji
        ? oldLevel >= LevelModel.MAX_KANA_LEVEL
        : oldLevel >= LevelModel.MAX_KANJI_LEVEL;
    ;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        children: [
          Titler(
            _isMax ? "MAX" : oldLevel.toString(),
            color: widget.fillColor,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 4, 3),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Write(
                  _isMax ? "100%" : (_width * 100).toInt().toString() + "%",
                  color: widget.fillColor,
                ),
              ],
            ),
          ),
          Stack(
            children: [
              Container(
                height: 5,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(4),
                  color: widget.emptyColor,
                ),
              ),
              AnimatedSize(
                  duration: Duration(milliseconds: duration - 100),
                  child: FractionallySizedBox(
                    widthFactor: _isMax ? 1 : _width,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        height: 5,
                        color: widget.fillColor,
                      ),
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }
}

class MainExpBar extends StatefulWidget {
  @override
  State<MainExpBar> createState() => _MainExpBarState();
}

class _MainExpBarState extends State<MainExpBar> {
  final int duration = 400;
  Timer? timer;
  int step = 0;
  int lvl = 0;
  int oldLevel = 0;
  double _width = 0;
  double _maxWidth = 0;
  int expMax = 0;
  int expCurrent = 0;

  void updateWidth() async {
    if (oldLevel == lvl) {
      setState(() => _width = _maxWidth);
    } else {
      setState(() => _width = 1);
      await Future.delayed(Duration(milliseconds: duration));
      oldLevel = lvl;
      calculateExps();
      setState(() => _width = 0);
    }
  }

  void caclulatLevel(BuildContext context) {
    double _levelTotal = KB.of(context).cabinet.fullLevelExp();

    oldLevel = KB.of(context).cabinet.fullLevel();

    lvl = _levelTotal.toInt();

    _maxWidth = _levelTotal - lvl;
    calculateExps();
  }

  void calculateExps() {
    expMax = LevelModel.getTotalLevelExp(oldLevel).toInt();
    expCurrent = (oldLevel == lvl) ? (expMax * _maxWidth).toInt() : expMax;
  }

  @override
  void initState() {
    caclulatLevel(context);
    if (oldLevel == lvl) {
      _width = _maxWidth;
    } else {
      timer = Timer.periodic(Duration(milliseconds: duration * 3), (timer) {
        if (oldLevel >= lvl) {
          timer.cancel();
          updateWidth();
          KB.of(context).cabinet.writeFullLevel(lvl);
        } else {
          updateWidth();
        }
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themer = ThemeProvider.get(context);
    final Color emptyColor = themer.colorScheme.secondary;
    final Color fillColor = themer.colorScheme.onSecondary;

    final bool _maxLevel = oldLevel >= LevelModel.MAX_LEVEL;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Write((_maxLevel ? expMax.toString() : expCurrent.toString()) +
                    "/" +
                    expMax.toString()),
                Stack(
                  children: [
                    Container(
                      height: 7,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: emptyColor,
                      ),
                    ),
                    AnimatedSize(
                        duration: Duration(milliseconds: duration - 100),
                        child: FractionallySizedBox(
                          widthFactor: _maxLevel ? 1 : _width,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              height: 7,
                              color: fillColor,
                            ),
                          ),
                        )),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 10),
          LevelIndicatorAnimated(_maxLevel ? "MAX" : "$oldLevel", 1.5, 4),
        ],
      ),
    );
  }
}

class LevelIndicatorAnimated extends StatefulWidget {
  final int duration;
  final double size;
  final String text;
  const LevelIndicatorAnimated(this.text, this.size, this.duration, {Key? key})
      : super(key: key);

  @override
  State<LevelIndicatorAnimated> createState() => _LevelIndicatorAnimatedState();
}

class _LevelIndicatorAnimatedState extends State<LevelIndicatorAnimated> {
  Timer? timer;
  double fade = 1;

  @override
  void initState() {
    timer = Timer.periodic(Duration(seconds: widget.duration), (timer) {
      setState(() {
        if (fade != 1) {
          fade = 1;
        } else {
          fade = 0.4;
        }
      });
    });
    super.initState();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);
    return AnimatedOpacity(
      onEnd: () => setState(() => fade = 1),
      opacity: fade,
      duration: Duration(milliseconds: 200),
      child: Container(
        height: widget.size * 30,
        child: Center(
          child: Titler(
            widget.text,
            color: themer.colorScheme.tertiary,
            scale: widget.size,
          ),
        ),
      ),
    );
  }
}
