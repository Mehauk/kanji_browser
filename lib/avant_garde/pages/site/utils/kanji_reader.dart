import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/pages/site/utils/dictionary_view.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';
import 'package:kanji_browser/config/config.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:translator/translator.dart';

class KanjiReader extends StatefulWidget {
  final Future<String> pageData;
  const KanjiReader(this.pageData, {super.key});

  @override
  State<KanjiReader> createState() => _KanjiReaderState();
}

class _KanjiReaderState extends State<KanjiReader> {
  late final Mecab _cab;
  late ScrollController _controller;
  late Future<List<TextSpan>> _data;
  bool _loading = false;
  bool _scrolling = false;
  DictionaryEntry? _entry;
  Future<Translation>? _translation;

  // ads
  BannerAd? _bad;

  Future<void> _getDictionaryEntry(TokenNode node) async {
    // start
    _translation = null;
    setState(() => _loading = true);

    // vars
    String word = node.surface;
    String baseWord = node.features[node.features.length - 3];
    String baseSound = node.features[node.features.length - 1];

    if (baseWord == "*") baseWord = word;

    // lookup
    Map<String, Object?>? _wordMap = await FileCabinet.getEntry(word);

    // lookup failed 1
    _wordMap = _wordMap ?? await FileCabinet.getEntry(baseWord);

    // either lookup worked
    if (_wordMap != null) FileCabinet.visitEntry(_wordMap["word"] as String);

    // lookup failed 2
    _wordMap = _wordMap ??
        {
          "letters": word,
          "sounds": baseSound,
          "mean": "",
          "freq": 0.0,
        };

    // kanji lookups
    List<KanjiEntry> kanjis =
        (await FileCabinet.getKanjiSounds(_wordMap["letters"] as String))
            .map((e) => KanjiEntry(e))
            .toList();

    // update Dictionary Entry
    _entry = DictionaryEntry(_wordMap, kanjis: kanjis);

    // end
    setState(() => _loading = false);
  }

  Future<List<TextSpan>> _streamData() async {
    List<TextSpan> data = [];
    final String docString = (await widget.pageData);

    final dom.Document doc = parse(docString
        .substring(1, docString.length - 1)
        .replaceAll("\\u003C", "<"));

    List<dom.Element> elems = doc.firstChild!.children[1]
        .getElementsByTagName("p"); // CAN ADD TO LIST OTHERS TYPES

    for (var el in elems) {
      List parsed = _cab.parse(el.text);
      data.add(
        TextSpan(
          text: '\n',
          children: parsed.map((e) {
            e as TokenNode;
            if (e.surface.contains('記号,空白,*,*')) return TextSpan();
            if (e.surface == "EOS")
              return (el.text == "")
                  ? TextSpan()
                  : WidgetSpan(
                      child: Opacity(
                        opacity: 0.5,
                        child: InkWell(
                          child: Icon(Icons.g_translate_outlined),
                          onTap: () {
                            _translation = el.text.translate();
                            setState(() {});
                          },
                        ),
                      ),
                    );
            return TextSpan(
              text: e.surface,
              recognizer: TapGestureRecognizer()
                ..onTap = () => _getDictionaryEntry(e),
            );
          }).toList(),
        ),
      );
    }
    return data;
  }

  void _scrollListen() {
    if (!_controller.position.isScrollingNotifier.value) {
      if (_scrolling) KB.getDataCabin(context).setOffset(_controller.offset);
    }

    _scrolling = _controller.position.isScrollingNotifier.value;
  }

  void _initController() {
    _controller = ScrollController(
        initialScrollOffset: KB.getDataCabin(context).getOffset() ?? 0);
  }

  void _initAds() {
    _bad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdvertRepository.bannerAdID,
      listener: AdvertRepository.bannerListner,
      request: const AdRequest(),
    )..load();

    KB.showInterAd(context);
  }

  @override
  void initState() {
    _data = _streamData();
    _cab = KB.getMeCab(context);
    _initController();
    _initAds();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themer = Theme.of(context);
    return Stack(
      children: [
        Container(
          color: themer.scaffoldBackgroundColor,
          child: Column(
            children: [
              // Dictionary
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    Expanded(
                      child: Container(
                        child: (_translation != null)
                            ? FutureBuilder<Translation>(
                                future: _translation,
                                builder: (context, snapshot) {
                                  print(snapshot.data?.text);
                                  final ThemeData themer = Theme.of(context);
                                  if (snapshot.hasData) {
                                    return Container(
                                      color: themer.scaffoldBackgroundColor,
                                      width: double.maxFinite,
                                      height: double.maxFinite,
                                      padding: const EdgeInsets.all(8),
                                      alignment: Alignment.center,
                                      child: SingleChildScrollView(
                                        child: Text(
                                          snapshot.data!.text,
                                          style: themer.textTheme.headline1,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    );
                                  }
                                  return Container(
                                    color: themer.scaffoldBackgroundColor,
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        LinearProgressIndicator(),
                                      ],
                                    ),
                                  );
                                },
                              )
                            : (_entry == null)
                                ? Center(
                                    child: SingleChildScrollView(
                                      child: RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                            style: themer.textTheme.headline1,
                                            children: [
                                              TextSpan(
                                                  text: "Click on a Word!\n\n"),
                                              TextSpan(text: "- OR -\n\n"),
                                              TextSpan(text: "Try the "),
                                              WidgetSpan(
                                                child: Icon(Icons.g_translate),
                                              ),
                                              TextSpan(text: " Icon."),
                                            ]),
                                      ),
                                    ),
                                  )
                                : DictionaryView(_entry!, key: UniqueKey()),
                        constraints: BoxConstraints(
                          maxWidth: Configuration.MAX_WIDTH,
                        ),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide()),
                        ),
                      ),
                    ),
                    if (_loading) LinearProgressIndicator(),
                  ],
                ),
              ),
              if (KB.of(context).enableAds)
                SizedBox(height: 50, child: AdWidget(ad: _bad!)),

              // Reader
              Expanded(
                flex: 8,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: FutureBuilder<List<TextSpan>>(
                    future: _data,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        ListView _lv = ListView(
                          controller: _controller,
                          children: [
                            RichText(
                              text: TextSpan(
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyText2
                                    ?.copyWith(fontSize: 28),
                                children: snapshot.data,
                              ),
                            ),
                            SizedBox(height: 5),
                            SizedBox(height: 5),
                            Titler("-END of Page!"),
                            SizedBox(height: 10),
                            Titler(
                              "If the page did not load propery try refreshing the page.\nSome pages might not work.",
                              scale: 0.7,
                            ),
                            SizedBox(height: 200),
                          ],
                        );

                        WidgetsBinding.instance
                            .addPostFrameCallback((timeStamp) {
                          _controller.position.isScrollingNotifier
                              .addListener(_scrollListen);
                        });

                        return _lv;
                      }

                      return Center(child: Titler("Loading...", scale: 2));
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
