import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/pages/util/palette.dart';

class ThemeProvider {
  static ThemeData get(BuildContext context) {
    ThemeData themer;
    if (KB.of(context)!.darkMode) {
      themer = Palette.darkTheme;
    } else {
      themer = Palette.lightTheme;
    }
    return themer;
  }

  static TextStyle? textArbitrator(BuildContext context,
      {Color? color, double? size, bool errors = false}) {
    ThemeData themer = ThemeProvider.get(context);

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
}
