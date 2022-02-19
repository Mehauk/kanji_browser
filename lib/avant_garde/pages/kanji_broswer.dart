import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/land/anchor.dart';
import 'package:kanji_browser/avant_garde/pages/util/palette.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/avant_garde/repository/compass.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';

class KanjiBrowser extends StatefulWidget {
  @override
  State<KanjiBrowser> createState() => KB();
}

class KB extends State<KanjiBrowser> {
  final GlobalKey<NavigatorState> navKey = GlobalKey();
  AdvertRepository advert = AdvertRepository();
  FileCabinet cabinet = FileCabinet();
  bool darkMode = false;

  static KB? of(BuildContext context) => context.findAncestorStateOfType<KB>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: Palette.lightTheme,
      darkTheme: Palette.darkTheme,
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: LightHouse(),
    );
  }

  // for dark to light and back
  void toggleTheme() {
    setState(() {
      darkMode = !darkMode;
    });
  }
}
