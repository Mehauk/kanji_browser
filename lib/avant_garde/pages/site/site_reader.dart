import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/pages/land/landing.dart';
import 'package:kanji_browser/avant_garde/pages/land/me_drawer.dart';
import 'package:kanji_browser/avant_garde/repository/compass.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/bottom_nav.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';

class SiteReader extends StatelessWidget {
  SiteReader({Key? key}) : super(key: key);

  // For about page
  void aboutToggle(BuildContext context) => Compass.of(context)!.toggleAbout();

  // for dark to light and back
  void themeToggle(BuildContext context) => KB.of(context)!.toggleTheme();

  @override
  Widget build(BuildContext context) {
    int pageIdex = Compass.of(context)!.pageIdex;
    List<Widget>? actions;
    Widget? title;
    Drawer? drawer;

    switch (pageIdex) {
      case 1:
        title = Heading("Bookmarks");
        drawer = null;
        actions = null;
        break;
      case 2:
        title = Heading("");
        drawer = MeDrawer.getDrawer(context, aboutToggle);
        actions = [
          IconButton(
            onPressed: () => themeToggle(context),
            icon: Icon(Icons.wb_sunny),
          ),
        ];

        break;
      case 3:
        title = Heading("CHANGEME");
        drawer = null;
        break;
      default:
    }

    return Scaffold(
      //appBar
      appBar: AppBar(
        title: title,
        centerTitle: true,
        actions: actions,
      ),

      //Stuff inside scaffold
      body: Land(),

      drawer: drawer,

      //CustomBorromNav
      bottomNavigationBar: BarBottom(
        idex0: pageIdex.toDouble(),
      ),
    );
  }
}
