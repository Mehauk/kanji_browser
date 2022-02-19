import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/repository/paginator.dart';

class LightHouse extends StatefulWidget {
  @override
  State<LightHouse> createState() => Compass();
}

class Compass extends State<LightHouse> {
  final GlobalKey<NavigatorState> navKey = GlobalKey();
  int pageIdex = 2;

  List<Widget> pages = [Paginator.anchor()];

  static Compass? of(BuildContext context) =>
      context.findAncestorStateOfType<Compass>();

  @override
  Widget build(BuildContext context) {
    pages = pages;
    return WillPopScope(
      onWillPop: () async {
        navKey.currentState!.maybePop();
        return false;
      },
      child: Stack(
        children: pages,
      ),
    );
  }

  void addPage(Paginator page) => setState(() => pages.add(page));

  void popPage() => setState(() => pages.removeLast());

  void toggleAbout() => addPage(Paginator.about());

  void togglePage(int idex) {
    pageIdex = idex;
    pages.remove(Paginator.bookmarks());
    pages.remove(Paginator.anchor());
    pages.remove(Paginator.siteReader());
    switch (pageIdex) {
      case 1:
        pages.add(Paginator.bookmarks());
        break;
      case 2:
        pages.add(Paginator.anchor());
        break;
      case 3:
        pages.add(Paginator.siteReader());
        break;
      default:
    }
  }
}
