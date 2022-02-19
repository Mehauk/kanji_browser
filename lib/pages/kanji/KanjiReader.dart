import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/pages/Home.dart';
import 'package:kanji_browser/pages/kanji/Textify.dart';
import 'package:kanji_browser/theme/Theme.dart';
import 'package:mecab_dart/mecab_dart.dart';

import 'package:html/parser.dart' as parser;

class KanjiReader extends StatefulWidget {
  final Future<String> document;
  final url;
  final InterstitialAd? ad;
  const KanjiReader({Key? key, required this.document, this.url, this.ad})
      : super(key: key);

  @override
  _KanjiReaderState createState() => _KanjiReaderState();
}

class _KanjiReaderState extends State<KanjiReader> {
  Future<KanjiTextify> loadPage(context) async {
    String data = await widget.document;
    var doc = parser.parse(data);
    List elems = doc.body!.getElementsByTagName("p");
    List dim3 = [];
    for (var elem in elems) {
      String concoction = "";
      try {
        String temp = elem.firstChild.text;
        if (temp != '') {
          concoction = temp;
        } else {
          temp = elem.text;
          if (temp != '') {
            concoction = temp;
          }
        }
      } catch (e) {
        concoction = elem.text;
      }

      List temp0 = concoction.split(' ');
      for (var part in temp0) {
        dim3.addAll(kanjiCreator(part, HomePState.of(context)!.tagger));
        dim3.add(SpacerV1());
      }
      dim3.add(SpacerV2());
    }
    return KanjiTextify(tokens: dim3);
  }

  void loadAD() {
    if (widget.ad != null) {
      widget.ad!.isLoaded().then((value) {
        if (value) {
          widget.ad!.show();
        }
      });
    }
  }

  @override
  void didChangeDependencies() {
    loadAD(); // BLOCK FOR PAID
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return Container(
      color: themer.scaffoldBackgroundColor,
      width: double.infinity,
      height: double.infinity,
      child: FutureBuilder<KanjiTextify>(
        future: loadPage(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return snapshot.data!;
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}

class SpacerV1 {
  String surface = ' ';
}

class SpacerV2 {
  String surface = '\n';
}

List kanjiCreator(String concoction, Mecab tagger) {
  return tagger.parse(concoction);
}

class Addist extends StatefulWidget {
  Addist({Key? key}) : super(key: key);

  @override
  _AddistState createState() => _AddistState();
}

class _AddistState extends State<Addist> {
  InterstitialAd? adder;
  int state = 5;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: 15,
          right: 15,
          child: IconButton(onPressed: null, icon: Icon(Icons.close)),
        ),
      ],
    );
  }
}
