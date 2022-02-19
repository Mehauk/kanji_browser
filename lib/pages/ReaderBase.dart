import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/tools/Ad_State.dart';
import 'package:kanji_browser/tools/FileExplorer.dart';
import 'package:kanji_browser/pages/Home.dart';
import 'package:kanji_browser/theme/Texting.dart';
import 'package:provider/provider.dart';

import 'kanji/KanjiReader.dart';
import 'site/SiteReader.dart';

class BaseReader extends StatefulWidget {
  final String url;
  const BaseReader({Key? key, required this.url}) : super(key: key);

  @override
  _BaseReaderState createState() => _BaseReaderState();
}

class _BaseReaderState extends State<BaseReader> {
  bool isReading = false;
  bool isFaving = false;
  bool marked = true;
  bool marked2 = true;
  bool doneLookup = false;
  bool doneLookup2 = false;
  bool cantPress = false;
  Future<String>? document;
  bool keyState = true;
  String currentPage = '';
  String? currentTitle;
  InterstitialAd? inter;

  void checkBookmark() async {
    String? result = await fileCabinet.readBookmarks();

    try {
      if (result != null) {
        for (var line in result.split('\n')) {
          List<String> temper = line.split('||092|');
          if (currentPage == temper[1]) {
            setState(() {
              marked = true;
              doneLookup = true;
            });
            return null;
          }
        }
      }
    } catch (_) {}
    setState(() {
      doneLookup = true;
      marked = false;
    });
  }

  void checkTabs() async {
    String? result = await fileCabinet.readTabs();

    try {
      if (result != null) {
        for (var line in result.split('\n')) {
          List<String> temper = line.split('||092|');
          if (currentPage == temper[1]) {
            setState(() {
              marked2 = true;
              doneLookup2 = true;
            });
            return null;
          }
        }
      }
    } catch (_) {}
    setState(() {
      doneLookup2 = true;
      marked2 = false;
    });
  }

  void bookmark() async {
    String? result = await fileCabinet.readBookmarks();
    if (!marked) {
      if (result != null) {
        if (result.contains(currentTitle!)) {
          List<String>? replacer = result.split('\n');
          for (var i = 0; i < replacer.length; i++) {
            try {
              if (replacer[i].contains(currentTitle!)) {
                replacer.removeAt(i);
              }
            } catch (_) {}
          }
          result = replacer.join('\n');
        }
        result += '$currentTitle||092|$currentPage\n';
        fileCabinet.writeBookmarks(result);
      } else {
        fileCabinet.writeBookmarks('$currentTitle||092|$currentPage\n');
      }
      marked = true;
    } else {
      List<String>? replacer = result?.split('\n');
      if (replacer != null) {
        for (var i = 0; i < replacer.length; i++) {
          try {
            if (replacer[i] == '$currentTitle||092|$currentPage') {
              replacer.removeAt(i);
            }
          } catch (_) {}
        }
        fileCabinet.writeBookmarks(replacer.join('\n'));
      }
      marked = false;
    }
    setState(() {});
  }

  void tabmark() async {
    String? result = await fileCabinet.readTabs();
    if (!marked2) {
      if (result != null) {
        if (result.contains(currentTitle!)) {
          List<String>? replacer = result.split('\n');
          for (var i = 0; i < replacer.length; i++) {
            try {
              if (replacer[i].contains(currentTitle!)) {
                replacer.removeAt(i);
              }
            } catch (_) {}
          }
          result = replacer.join('\n');
        }
        result += '$currentTitle||092|$currentPage\n';
        fileCabinet.writeTabs(result);
      } else {
        fileCabinet.writeTabs('$currentTitle||092|$currentPage\n');
      }
      marked2 = true;
    } else {
      List<String>? replacer = result?.split('\n');
      if (replacer != null) {
        for (var i = 0; i < replacer.length; i++) {
          try {
            if (replacer[i] == '$currentTitle||092|$currentPage') {
              replacer.removeAt(i);
            }
          } catch (_) {}
        }
        fileCabinet.writeTabs(replacer.join('\n'));
      }
      marked2 = false;
    }
    setState(() {});
  }

  loadInter() async {
    final adState = Provider.of<AdState>(context, listen: false);
    InterstitialAd interAd = InterstitialAd(
      adUnitId: adState.adID,
      listener: adState.adListener,
      request: AdRequest(),
    );
    adState.setAd(interAd);
    final _ = await adState.initialization;
    inter = interAd;
    await inter!.load();
  }

  @override
  void initState() {
    super.initState();
    loadInter(); // BLOCK FOR PAID
    currentPage = widget.url;
  }

  @override
  Widget build(BuildContext context) {
    String keyKey = keyState ? '1' : '0';
    return Stack(
      children: [
        Center(child: Write("...")),
        SiteReader(
          url: widget.url,
          key: Key(keyKey),
          urlChange: (newUrl) {
            currentPage = newUrl;
            checkBookmark();
            checkTabs();
          },
          titleC: (value) {
            setState(() {
              currentTitle = value;
            });
          },
          buttonClose: (_) {
            setState(() {
              loadInter(); // BLOCK FOR PAID
              cantPress = true;
              doneLookup = false;
              marked = true;
              doneLookup2 = false;
              marked2 = true;
            });
          },
          doc: (doco) {
            setState(() {
              document = doco;
              if (!HomePState.doOverride) {
                HomePState.doOverride = true;
              } else {
                HomePState.offsetOverride = 1;
              }
              cantPress = false;
            });
          },
        ),
        if (isReading)
          KanjiReader(
            document: document!,
            url: currentPage,
            ad: inter,
          ),
        Positioned(
          bottom: 83,
          right: 10,
          child: FloatingActionButton(
            onPressed: (cantPress)
                ? null
                : () {
                    setState(() {
                      isReading = !isReading;
                      HomePState.of(context)?.isReading = isReading;
                    });
                  },
            child: (cantPress)
                ? CircularProgressIndicator()
                : Icon(Icons.translate_rounded),
            mini: true,
          ),
        ),
        Positioned(
            right: 0,
            top: 10,
            child: Column(
              children: [
                IconButton(
                  onPressed: (currentTitle == null) ? null : bookmark,
                  icon: Icon(
                    (!marked)
                        ? Icons.bookmark_add_outlined
                        : Icons.bookmark_added,
                    color: (currentTitle == null || !doneLookup)
                        ? Colors.transparent
                        : Colors.amber,
                    size: 30,
                  ),
                ),
                IconButton(
                  onPressed: (currentTitle == null) ? null : tabmark,
                  icon: Icon(
                    (!marked2) ? Icons.add_circle : Icons.check,
                    color: (currentTitle == null || !doneLookup2)
                        ? Colors.transparent
                        : Colors.amber,
                    size: 30,
                  ),
                ),
              ],
            ))
      ],
    );
  }
}
