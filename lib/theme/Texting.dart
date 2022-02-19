import 'package:flutter/material.dart';
import 'package:kanji_browser/theme/Theme.dart';

class Titler extends StatelessWidget {
  final data;
  final Color? color;
  const Titler(this.data, {Key? key, this.color}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return Text(
      data,
      style: (color == null)
          ? themer.textTheme.headline1
          : themer.textTheme.headline1!.copyWith(color: color),
    );
  }
}

class Heading extends StatelessWidget {
  final data;
  final Function? onTap;
  const Heading(this.data, {Key? key, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return InkWell(
      onTap: onTap == null ? null : () => onTap!(),
      child: Text(
        data,
        style: themer.textTheme.headline2,
        overflow: TextOverflow.fade,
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
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return Text(
      data,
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

TextStyle? textArbitrator({Color? color, double? size, bool errors = false}) {
  ThemeData themer;
  if (currentTheme.currentTheme == ThemeMode.dark) {
    themer = CustomTheme.darkTheme;
  } else {
    themer = CustomTheme.lightTheme;
  }
  if (errors) {
    return themer.textTheme.bodyText2?.copyWith(color: themer.errorColor);
  }
  if (color == null && size == null) {
    return themer.textTheme.bodyText2;
  }
  if (color == null) {
    return themer.textTheme.bodyText2?.copyWith(fontSize: size);
  }
  if (size == null) {
    return themer.textTheme.bodyText2?.copyWith(color: color);
  }
  return themer.textTheme.bodyText2?.copyWith(color: color, fontSize: size);
}
