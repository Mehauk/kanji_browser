import 'dart:io';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:kanji_browser/tools/FileExplorer.dart';
import 'package:kanji_browser/pages/Home.dart';
import 'package:kanji_browser/pieces/Logo.dart';
import 'package:kanji_browser/theme/Texting.dart';

class StartPage extends StatelessWidget {
  final Color color;
  final bool _ads = true; // FALSE FOR PAID
  const StartPage({Key? key, required this.color}) : super(key: key);

  Future<List<Widget>> populate() async {
    String? _use = await fileCabinet.readTabs();
    List<Widget> temper = [
      MainItem(
        url: "https://syosetu.com/",
        title: "Syosetu Archive",
        hasThings: true,
      ),
      MainItem(
        url:
            "https://yomou.syosetu.com/search.php?search_type=novel&word=&button=",
        title: "Search Syosetu",
        hasThings: true,
      ),
    ];

    print(_use);

    if (_use != null) {
      for (var line in _use.split('\n')) {
        List<String> temp = line.split("||092|");
        try {
          temper.add(MainItem(
            url: temp[1],
            title: temp[0],
            hasThings: true,
          ));
        } catch (e) {}
      }
    }

    temper.add(Container(height: 30));

    return temper;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      width: double.infinity,
      color: color,
      child: Center(
        child: Column(
          children: [
            Logos(dim: 100, back: true, front: true),
            if (_ads)
              Container(
                margin: EdgeInsets.only(top: 20),
                height: 30,
                width: 120,
                child: FloatingActionButton.extended(
                  onPressed: () => launch(
                    (Platform.isAndroid)
                        ? 'https://play.google.com/store/apps/details?id=com.kanji_browser.paid'
                        : 'https://play.google.com/store/apps/details?id=com.kanji_browser.paid',
                  ),
                  label: Write(
                    'Remove Ads',
                    color: Colors.black,
                  ),
                ),
              ),
            Container(
              margin: EdgeInsets.only(top: 30),
              height: 30,
              child: Write(
                'Click on a page below!',
                ta: TextAlign.center,
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.fromLTRB(10, 10, 10, 0),
                child: FutureBuilder(
                  future: populate(),
                  builder: (context, AsyncSnapshot<List<Widget>> snapshot) {
                    if (snapshot.hasData) {
                      return ListView(
                        children: snapshot.data!,
                      );
                    } else if (snapshot.hasError) {
                      return Center(child: Text(snapshot.error.toString()));
                    } else {
                      return Center(child: CircularProgressIndicator());
                    }
                  },
                ),
              ),
            ),
            Container(
              height: 80,
              width: 200,
              child: Center(
                child: MainItem(
                  url: 'https://google.com//search?q=小説',
                  title: 'Search',
                  hasThings: true,
                  useIcon: true,
                ),
              ),
            ),
            Container(
              height: 120,
              child: Write(
                'The current list will be updated with \nmore pages per request!',
                ta: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MainItem extends StatelessWidget {
  final String? url;
  final String? title;
  final bool hasThings;
  final bool useIcon;
  const MainItem({
    Key? key,
    this.url,
    this.title,
    this.hasThings = false,
    this.useIcon = false,
  }) : super(key: key);

  // void _removeItem() async {
  //   String? result = await fileCabinet.readBookmarks();
  //   if (result != null) {
  //     List<String> tempx = result.split('\n');
  //     for (var i = 0; i < tempx.length; i++) {
  //       if (tempx[i].contains(url!)) {
  //         tempx.removeAt(i);
  //         break;
  //       }
  //     }
  //     fileCabinet.writeTabs(tempx.join('\n'));
  //   }
  // }

  // void _addItem() {
  //   print('AddME');
  // }

  @override
  Widget build(BuildContext context) {
    void _goToUrl() {
      var temp = HomePState.of(context);
      temp?.currentBookmark = url!;
      temp?.title = url!;
      temp?.useSearch = temp.toggleSearching;
      temp?.gBK.urlUpdate();
      temp?.toggleBookmark();
    }

    return Stack(
      children: [
        Container(
          height: 35,
          width: double.infinity,
          margin: EdgeInsets.all(5),
          child: RawMaterialButton(
            elevation: 2,
            onPressed: (hasThings) ? _goToUrl : null,
            shape: RoundedRectangleBorder(
              side: BorderSide(),
              borderRadius: BorderRadius.all(Radius.circular(25)),
            ),
            child: Heading(
              (hasThings) ? title! : '+',
            ),
          ),
        ),
        Positioned(
          right: 0,
          child: IconButton(
            color: Colors.amber,
            disabledColor: Colors.transparent,
            icon: Icon(
              Icons.close,
              size: 14,
            ),
            onPressed: null,
          ),
        )
      ],
    );
  }
}
