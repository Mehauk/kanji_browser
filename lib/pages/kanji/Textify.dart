import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as parser;
import 'package:kanji_browser/tools/Ad_State.dart';
import 'package:kanji_browser/theme/Texting.dart';
import 'package:provider/provider.dart';

import '../../pieces/Contexture.dart';
import '../Home.dart';

class KanjiTextify extends StatefulWidget {
  final List tokens;
  const KanjiTextify({required this.tokens, Key? key}) : super(key: key);

  @override
  _KanjiTextifyState createState() => _KanjiTextifyState();
}

class _KanjiTextifyState extends State<KanjiTextify> {
  ScrollController _scrollController = new ScrollController(
    initialScrollOffset: 0.0,
    keepScrollOffset: true,
  );
  ScrollController _scrollController1 = new ScrollController(
    initialScrollOffset:
        (HomePState.offsetOverride == null) ? HomePState.scrollOld : 0.0,
    keepScrollOffset: true,
  );
  bool lookUp = false;
  bool color = false;
  List<Color> colors = [Colors.redAccent, Colors.amber];
  double fonter = 40;
  double fonter2 = 30;
  String x = "";
  List<String> xParts = [];
  String xAhead = '';
  String xBase = '';
  String y = "";
  List<String> yParts = [];
  String yIfError = '';
  Future<String> useable = Future.value('');
  List<bool> indexer0 = [];
  List<String> pinecone = [];
  List<dynamic> porcupine = [];
  String meaning = '';
  int save = 0;
  BannerAd? banner;
  BannerAd? banner2;

  _scrollListen() {
    if (_scrollController1.position.isScrollingNotifier.value) {
      save += 1;
      if (save == 3) {
        save = 0;
        try {
          HomePState.scrollOld = _scrollController1.offset;
          HomePState.of(context)!
              .prefs
              ?.setDouble("offSet", _scrollController1.offset);
        } catch (_) {}
      }
    }
  }

  void loadAD() {
    final adstate = Provider.of<AdState>(context);
    adstate.initialization.then((value) {
      setState(() {
        banner = BannerAd(
          size: AdSize.banner,
          adUnitId: adstate.bannerID,
          listener: adstate.adListener,
          request: AdRequest(),
        )..load();
        banner2 = BannerAd(
          size: AdSize.banner,
          adUnitId: adstate.bannerID,
          listener: adstate.adListener,
          request: AdRequest(),
        )..load();
      });
    });
  }

  @override
  void initState() {
    if (HomePState.offsetOverride != null) {
      HomePState.offsetOverride = null;
      HomePState.scrollOld = 0;
    }

    super.initState();
    _scrollController1.addListener(_scrollListen);
  }

  @override
  void didChangeDependencies() {
    loadAD(); // BLOCK FOR PAID
    super.didChangeDependencies();
  }

  @override
  void dispose() {
    super.dispose();
    _scrollController1.removeListener(_scrollListen);
    _scrollController.dispose();
    _scrollController1.dispose();
  }

  Future<String> concatenator() async {
    var hState = HomePState.of(context)!;
    http.Response res;
    try {
      if (x == '僕') {
        xBase = '僕-1';
      } else if (x == 'ここ') {
        xBase = '此処';
      }
      res = await http.get(
        Uri.parse('https://jisho.org/word/' + xBase),
      );
      if (res.statusCode != 200) {
        throw 'StatusCode Error';
      }
    } catch (e) {
      res = await http.get(Uri.parse('https://jisho.org/search/' + xBase));
      String ldata = res.body;
      var ldoc = parser.parse(ldata);
      var lelem = ldoc.getElementsByClassName("concept_light clearfix")[0];
      var link = lelem.getElementsByClassName("light-details_link")[0];
      res = await http.get(Uri.parse('https:' + link.attributes['href']!));
    }

    String data = res.body;
    String use = '';
    bool first = true;
    indexer0 = [];
    xParts = [];
    yParts = [];
    var doc = parser.parse(data);
    var furigana;
    var element;
    var element0;
    try {
      element = doc.getElementsByClassName("furigana-justify");
      element0 = element[0];
      furigana = element0.getElementsByTagName('rt');
    } catch (e) {
      element = doc.getElementsByClassName("furigana");
      element0 = element[0];
      furigana = element0.getElementsByTagName('span');
    }
    var xfinder0 = doc.getElementsByClassName(
        "concept_light-readings japanese japanese_gothic")[0];
    xfinder0 = xfinder0.getElementsByClassName("text")[0];
    x = xfinder0.text.trim();
    for (var i = 0; i < furigana.length; i++) {
      if (furigana[i].text != '') {
        first = true;
        yParts.add(furigana[i].text);
        xParts.add(x[i]);
        indexer0.add(true);
      } else if (hState.bigBoi.contains(x[i])) {
        if (first) {
          xParts.add(x[i]);
          yParts.add(x[i]);
          indexer0.add(false);
          first = false;
        } else {
          xParts[xParts.length - 1] += x[i];
          yParts[yParts.length - 1] += x[i];
        }
      } else {
        first = true;
        xParts[xParts.length - 1] += x[i];
      }
    }
    if (yParts.length != xParts.length || xParts.join() != x) {
      print(xParts.join());
      xParts = [x];
    }

    porcupine = [];
    pinecone = [];
    meaning = doc.getElementsByClassName("meaning-meaning")[0].text;
    element = doc.getElementsByClassName("kanji_light_content");
    for (var item in element) {
      List<dynamic> porker = [];
      List<String> users = [
        "meanings english sense",
        "kun readings",
        "on readings",
      ];

      pinecone.add(item.getElementsByClassName("literal_block")[0].text.trim());

      for (var user in users) {
        try {
          var gTer0 = item.getElementsByClassName(user)[0];
          var gTer = gTer0.getElementsByTagName('span');
          List<String> tempo = [];
          for (var span in gTer) {
            tempo.add(span.text);
          }
          porker.add(tempo);
        } catch (e) {
          porker.add([user.split(" ")[0] + ':']);
        }
      }
      porcupine.add(porker);
    }
    return use;
  }

  List<TextSpan> maker() {
    List<TextSpan> tempo = [];
    List<TextSpan> tempo0 = [];
    int col = 0;
    if (indexer0.length > xParts.length) {
      col = 0;
      tempo.add(
        TextSpan(
          text: yParts.join(),
          style: textArbitrator(color: colors[col], size: fonter),
        ),
      );
      tempo0.add(
        TextSpan(
          text: xParts.join(),
          style: textArbitrator(color: colors[col], size: fonter),
        ),
      );
    } else {
      for (var i = 0; i < indexer0.length; i++) {
        if (indexer0[i]) {
          if (color) {
            color = false;
            col = 0;
          } else {
            color = true;
            col = 1;
          }
          tempo.add(
            TextSpan(
              text: yParts[i],
              style: textArbitrator(color: colors[col], size: fonter),
            ),
          );
          tempo0.add(
            TextSpan(
              text: xParts[i],
              style: textArbitrator(color: colors[col], size: fonter),
            ),
          );
        } else {
          tempo.add(TextSpan(text: yParts[i]));
          tempo0.add(TextSpan(text: xParts[i]));
        }
      }
    }
    tempo.add(TextSpan(text: '\n' + meaning, style: textArbitrator(size: 20)));
    tempo0.add(TextSpan(text: '\n'));
    tempo0.addAll(tempo);
    return tempo0;
  }

  List<Widget> maker2() {
    List<Widget> temper = [];
    temper.add(
      RichText(
        text: TextSpan(
          style: textArbitrator(size: fonter),
          children: maker(),
        ),
        textAlign: TextAlign.center,
        softWrap: true,
      ),
    );

    for (var i = 0; i < pinecone.length; i++) {
      temper.add(Contexture(
        kanji: pinecone[i],
        dim2: porcupine[i],
        size: fonter / 3,
      ));
    }

    temper.add(Write('This data is provided by https://jisho.org/'));

    return temper;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: textArbitrator()!.color!,
                ),
              ),
            ),
            width: double.infinity,
            child: FutureBuilder(
              future: useable,
              builder: (BuildContext context, AsyncSnapshot snapshot) {
                if (snapshot.hasData) {
                  y = snapshot.data;
                  return Scrollbar(
                    isAlwaysShown: true,
                    controller: _scrollController,
                    interactive: false,
                    thickness: 1,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Container(
                        child: Column(
                          children: maker2(),
                        ),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  y = yIfError;
                  try {
                    return SingleChildScrollView(
                      child: Text(
                        x + '\n' + y,
                        style: textArbitrator(size: fonter),
                        textAlign: TextAlign.center,
                        softWrap: true,
                      ),
                    );
                  } catch (e) {
                    return Center(child: Text("Click on a Word!"));
                  }
                } else {
                  if (x == "") {
                    return Center(child: Text("Click on a Word!"));
                  } else {
                    return Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                }
              },
            ),
          ),
          flex: 3,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 5, 0),
            child: ListView(
              controller: _scrollController1,
              children: [
                if (banner != null)
                  Container(
                    height: 60,
                    width: double.infinity,
                    child: (banner == null)
                        ? CircularProgressIndicator()
                        : AdWidget(ad: banner!),
                  ),
                RichText(
                  text: TextSpan(
                    style: textArbitrator(size: 30),
                    children: [
                      TextSpan(
                          text: '\n', style: textArbitrator(size: fonter2)),
                      for (var token in widget.tokens)
                        // Save token surface to dictionary
                        // Display atop/ontop of rest of page (under dictpart)
                        if (token.surface != 'EOS' &&
                            !token.surface.contains('記号,空白,*,*'))
                          TextSpan(
                              text: token.surface,
                              recognizer: TapGestureRecognizer()
                                ..onTap = () {
                                  try {
                                    _scrollController.jumpTo(0.0);
                                  } catch (_) {}
                                  try {
                                    int temp = token.features.length;
                                    x = token.surface;
                                    try {
                                      if (x[x.length - 1] == 'っ') {
                                        x += widget
                                            .tokens[
                                                widget.tokens.indexOf(token) +
                                                    1]
                                            .surface;
                                      }
                                    } catch (_) {}
                                    xBase = token.features[temp - 3];
                                    y = token.features[temp - 1];
                                    yIfError = y;
                                    setState(() {
                                      useable = concatenator();
                                    });
                                  } catch (_) {
                                    try {
                                      useable = Future.value(y);
                                    } catch (_) {}
                                  }
                                }),
                      TextSpan(
                        text: '\n\n---Notice---\n\nPages such as directories or' +
                            ' search results will not fuction properly' +
                            '.\nThe app is designed for articles and online' +
                            ' novels.\n\n',
                        style: textArbitrator(size: 15, errors: true),
                      ),
                    ],
                  ),
                ),
                if (banner2 != null)
                  Container(
                    height: 60,
                    width: double.infinity,
                    child: (banner == null)
                        ? CircularProgressIndicator()
                        : AdWidget(ad: banner2!),
                  ),
                Container(height: 80),
              ],
            ),
          ),
          flex: 7,
        ),
      ],
    );
  }
}
