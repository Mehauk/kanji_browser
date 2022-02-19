import 'package:flutter/material.dart';
import 'package:kanji_browser/pages/Bookmarks.dart';
import 'package:kanji_browser/pages/ReaderBase.dart';
import 'package:kanji_browser/pages/StartingPage.dart';
import 'package:kanji_browser/theme/Theme.dart';

class LandingPage extends StatelessWidget {
  final pageIdex;
  final url;
  const LandingPage({
    Key? key,
    this.url,
    required this.pageIdex,
  }) : super(key: key);

  Widget build(BuildContext context) {
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return Stack(
      children: [
        BaseReader(
          url: url,
        ),
        if (pageIdex == 2) StartPage(color: themer.scaffoldBackgroundColor),
        if (pageIdex == 1) Bookmarks(color: themer.scaffoldBackgroundColor),
      ],
    );
  }
}
