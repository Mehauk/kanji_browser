import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/util/palette.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/avant_garde/repository/compass.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';

class KanjiBrowser extends StatefulWidget {
  final AdvertRepository _advertRepository;
  final FileCabinet _cabinet;

  const KanjiBrowser(
    this._advertRepository,
    this._cabinet, {
    Key? key,
  }) : super(key: key);
  @override
  State<KanjiBrowser> createState() => KB(_advertRepository, _cabinet);
}

class KB extends State<KanjiBrowser> {
  final AdvertRepository advertRepo;
  final FileCabinet cabinet;
  bool darkMode = false;

  KB(this.advertRepo, this.cabinet);

  static KB? of(BuildContext context) => context.findAncestorStateOfType<KB>();

  @override
  void initState() {
    darkMode = cabinet.readDarkness();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        theme: Palette.lightTheme,
        darkTheme: Palette.darkTheme,
        themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
        debugShowCheckedModeBanner: false,
        home: LightHouse());
  }

  // for dark to light and back
  void toggleTheme() {
    setState(() {
      darkMode = !darkMode;
      cabinet.writeDarkness(darkMode);
    });
  }
}
