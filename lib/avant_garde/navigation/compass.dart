import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/about/about.dart';
import 'package:kanji_browser/avant_garde/pages/bookmarks/bookmarks.dart';
import 'package:kanji_browser/avant_garde/pages/games/kana_game.dart';
import 'package:kanji_browser/avant_garde/pages/games/kanji_game.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/pages/land/anchor.dart';
import 'package:kanji_browser/avant_garde/pages/land/landing.dart';
import 'package:kanji_browser/avant_garde/pages/land/me_drawer.dart';
import 'package:kanji_browser/avant_garde/pages/site/site_reader.dart';
import 'package:kanji_browser/config/theme_getter.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/bottom_nav.dart';

class LightHouse extends StatefulWidget {
  @override
  State<LightHouse> createState() => Compass();
}

class Compass extends State<LightHouse> {
  final GlobalKey<NavigatorState> navKey = GlobalKey();
  bool onAbout = false;
  bool loadedSite = false;
  GameIsle? gameIsle;
  int pageIdex = 2;
  ThemeData? themer;
  Widget? leading;
  Widget? title;
  Widget? body;
  Drawer? drawer;
  List<Widget>? actions;

  void widgetDraw() {
    switch (pageIdex) {
      case 1:
        title = null;
        drawer = null;
        actions = null;
        body = Bookmarks();
        leading = null;
        break;

      case 2:
        title = null;
        drawer = (gameIsle == null)
            ? MeDrawer.getDrawer(context, toggleAbout)
            : null;
        actions = [
          IconButton(
            onPressed: () => KB.of(context).toggleTheme(),
            icon: Icon(Icons.wb_sunny),
          ),
        ];
        body = (gameIsle == null)
            ? Land()
            : ((gameIsle == GameIsle.Kana) ? KanaGame() : KanjiGame());
        leading = (gameIsle == null)
            ? null
            : BackButton(onPressed: () => toggleGame());
        break;

      case 3:
        title = null;
        drawer = null;
        actions = null;
        body = null;
        leading = null;
        break;
      default:
    }
  }

  static Compass? of(BuildContext context) =>
      context.findAncestorStateOfType<Compass>();

  @override
  Widget build(BuildContext context) {
    themer = ThemeProvider.get(context);
    widgetDraw();
    return Stack(
      children: [
        if (loadedSite)
          Anchor(
            pageIdex: pageIdex,
            body: SiteReaderPlus(),
          ),
        if (pageIdex != 3)
          Anchor(
            pageIdex: pageIdex,
            title: title,
            drawer: drawer,
            actions: actions,
            body: body,
            leading: leading,
          ),
        if (gameIsle == null)
          BarBottom(idex0: pageIdex.toDouble(), themer: themer!),
        if (onAbout) AboutPage(),
      ],
    );
  }

  void toggleAbout() => setState(() => onAbout = !onAbout);

  void togglePage(int i) {
    setState(() {
      if (i == 3) loadedSite = true;
      pageIdex = i;
    });
  }

  void toggleGame([GameIsle? gi]) => setState(() => gameIsle = gi);
}
