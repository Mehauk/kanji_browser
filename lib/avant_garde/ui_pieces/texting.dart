import 'package:flutter/material.dart';
import 'package:kanji_browser/config/theme_getter.dart';

class Titler extends StatelessWidget {
  final data;
  final double? scale;
  final Color? color;
  final TextOverflow overflow;
  const Titler(this.data,
      {Key? key, this.color, this.scale, this.overflow = TextOverflow.visible})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);
    return Text(
      data.toString(),
      style: (color == null)
          ? themer.textTheme.headline1
          : themer.textTheme.headline1!.copyWith(color: color),
      textScaleFactor: scale,
      overflow: overflow,
      softWrap: overflow == TextOverflow.visible,
    );
  }
}

class Heading extends StatelessWidget {
  final data;
  final Function? onTap;
  const Heading(this.data, {Key? key, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap == null ? null : () => onTap!(),
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Text(
          data.toString(),
          style: themer.textTheme.headline2,
          overflow: TextOverflow.fade,
        ),
      ),
    );
  }
}

class Write extends StatelessWidget {
  final data;
  final TextAlign ta;
  final TextOverflow overFlow;
  final bool wrap;
  final double scale;
  final TextDirection td;
  final Color? color;
  const Write(
    this.data, {
    Key? key,
    this.ta = TextAlign.left,
    this.td = TextDirection.ltr,
    this.overFlow = TextOverflow.fade,
    this.wrap = true,
    this.color,
    this.scale = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);

    return Text(
      data.toString(),
      style: (color == null)
          ? themer.textTheme.bodyText1
          : themer.textTheme.bodyText1!.copyWith(color: color),
      textAlign: ta,
      overflow: overFlow,
      softWrap: wrap,
      textScaleFactor: scale,
      textDirection: td,
    );
  }
}

class WriteJapanese extends StatelessWidget {
  final data;
  final TextAlign ta;
  final TextOverflow overFlow;
  final bool wrap;
  final double scale;
  final TextDirection td;
  final Color? color;
  const WriteJapanese(
    this.data, {
    Key? key,
    this.ta = TextAlign.left,
    this.td = TextDirection.ltr,
    this.overFlow = TextOverflow.fade,
    this.wrap = true,
    this.color,
    this.scale = 1,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);

    return Text(
      data.toString(),
      style: (color == null)
          ? themer.textTheme.bodyText2
          : themer.textTheme.bodyText2!.copyWith(color: color),
      textAlign: ta,
      overflow: overFlow,
      softWrap: wrap,
      textScaleFactor: scale,
      textDirection: td,
    );
  }
}
