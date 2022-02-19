import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/repository/paginator.dart';

class LightHouse extends StatefulWidget {
  @override
  State<LightHouse> createState() => Compass();
}

class Compass extends State<LightHouse> {
  final GlobalKey<NavigatorState> navKey = GlobalKey();
  int pageIdex = 2;

  List<MaterialPage> pages = [];

  Compass() {
    pages.add(Paginator.anchor(pageIdex));
  }

  static Compass? of(BuildContext context) =>
      context.findAncestorStateOfType<Compass>();

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        navKey.currentState!.maybePop();
        return false;
      },
      child: Navigator(
        pages: pages,
        key: navKey,
        onPopPage: (Route route, dynamic) {
          return false;
        },
      ),
    );
  }

  void addPage(Paginator page) {
    print(pages);
    setState(() {
      if (pages.contains(page)) {
        pages[pages.indexOf(page)] = page;
      } else {
        pages.add(page);
      }
    });
  }

  void popPage() => setState(() => pages.removeLast());

  void toggleAbout() {
    addPage(Paginator.about());
  }

  void togglePage(int idex) => addPage(Paginator.anchor(idex));
}
