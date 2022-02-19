import 'package:flutter/material.dart';
import 'package:kanji_browser/tools/FileExplorer.dart';
import 'package:kanji_browser/pages/Home.dart';
import 'package:kanji_browser/theme/Texting.dart';

class Bookmarks extends StatelessWidget {
  final Color color;
  const Bookmarks({Key? key, required this.color}) : super(key: key);

  Future<List<Widget>> maker() async {
    String? tempo;
    tempo = await fileCabinet.readBookmarks();
    if (tempo == null) {
      throw Error;
    }
    if (tempo.length < 5) {
      throw Error;
    }

    List<Widget> tempx = [
      Container(
        height: 15,
      )
    ];

    for (var line in tempo.split('\n')) {
      List<String> tempy = line.split('||092|');
      try {
        tempx.add(Bookmark(tempy[0], tempy[1]));
      } catch (_) {}
    }

    tempx.add(Container(height: 70));

    return tempx;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: color,
      child: Container(
        margin: EdgeInsets.all(20),
        child: FutureBuilder<List<Widget>>(
          future: maker(),
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              return ListView(
                children: snapshot.data ?? [Text('Error')],
              );
            } else if (snapshot.hasError) {
              return Column(
                children: [
                  Icon(
                    Icons.air,
                    size: 100,
                    color: Colors.white24,
                  ),
                  Titler("Empty"),
                ],
              );
            } else {
              return Center(
                child: Container(
                  child: CircularProgressIndicator(),
                  width: 80,
                  height: 80,
                ),
              );
            }
          },
        ),
      ),
    );
  }
}

class Bookmark extends StatelessWidget {
  final String title;
  final String url;
  const Bookmark(this.title, this.url, {Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () {
        var temp = HomePState.of(context);
        temp?.currentBookmark = url;
        temp?.title = url;
        temp?.useSearch = temp.toggleSearching;
        temp?.gBK.urlUpdate();
        temp?.toggleBookmark();
      },
      child: Container(
        decoration: BoxDecoration(border: Border(bottom: BorderSide())),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(
                    Icons.bookmark_outline,
                    size: 30,
                    color: Colors.amber,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Write(
                      title,
                      wrap: false,
                      scale: 1.6,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Container(width: 40),
                Expanded(
                  child: Write(
                    url,
                    wrap: false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
