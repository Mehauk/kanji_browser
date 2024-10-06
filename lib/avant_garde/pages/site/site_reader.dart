import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/pages/site/utils/kanji_reader.dart';
import 'package:kanji_browser/avant_garde/pages/site/utils/novel_finder.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/dialog.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/progress_indicator.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';
import 'package:translator/translator.dart';
import 'package:webview_flutter/webview_flutter.dart';

class SiteReaderPlus extends StatefulWidget {
  const SiteReaderPlus({super.key});

  @override
  State<SiteReaderPlus> createState() => _SiteReaderPlusState();
}

class _SiteReaderPlusState extends State<SiteReaderPlus> {
  String? _lastUrl;
  String? _lastSaveUrl;
  String? _pageTitle;
  bool _loading = false;
  bool _reading = false;
  WebViewController? _controller;
  final translator = GoogleTranslator();

  Future<String> _pageData = Future.value("NOPAGE");

  void updateCurl(String url) {
    // Reset reader offset for new page
    if (_lastUrl != url) KB.getDataCabin(context).setOffset(0);

    _lastUrl = url;
    KB.getDataCabin(context).setLastUrl(url);
  }

  @override
  void initState() {
    super.initState();
    _lastUrl = KB.getDataCabin(context).getLastUrl();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: (_reading)
            ? null
            : (_lastUrl == null)
                ? (_lastSaveUrl == null)
                    ? null
                    : IconButton(
                        onPressed: () {
                          setState(() {
                            _lastUrl = _lastSaveUrl;
                            _lastSaveUrl = null;
                          });
                        },
                        icon: Icon(Icons.close))
                : (_loading)
                    ? IconButton(
                        onPressed: () => null,
                        icon: Icon(Icons.access_time_outlined),
                        splashRadius: 20,
                      )
                    : IconButton(
                        onPressed: () => _controller?.reload(),
                        icon: Icon(Icons.refresh),
                        splashRadius: 20,
                      ),
        title: (_lastUrl == null)
            ? null
            : Heading(
                _reading ? _pageTitle ?? "N/A" : _lastUrl ?? "N/A",
                onTap: _reading
                    ? null
                    : () => setState(() {
                          _lastSaveUrl = _lastUrl;
                          _lastUrl = null;
                        }),
              ),
        actions: (_lastUrl == null)
            ? null
            : [
                if (!_reading)
                  IconButton(
                    onPressed: () async {
                      if (await _controller?.canGoBack() == true)
                        _controller?.goBack();
                    },
                    icon: Icon(Icons.arrow_back),
                    splashRadius: 20,
                  ),
                if (!_reading)
                  IconButton(
                    onPressed: () async {
                      if (await _controller?.canGoForward() == true)
                        _controller?.goForward();
                    },
                    icon: Icon(Icons.arrow_forward),
                    splashRadius: 20,
                  ),
                // Bookmarker
                _loading
                    ? const SizedBox(width: 34)
                    : FutureBuilder<bool?>(
                        future: FileCabinet.checkBookmark(
                          _pageTitle ?? "NOTITLE1223",
                          _lastUrl ?? "NOURL1223",
                        ),
                        builder: (context, snapshot) {
                          if (snapshot.hasData) {
                            return Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              alignment: Alignment.topRight,
                              child: Center(
                                child: InkWell(
                                  child: Icon(
                                    snapshot.data!
                                        ? Icons.bookmark_added
                                        : Icons.bookmark_add_outlined,
                                    size: 34,
                                  ),
                                  onTap: () async {
                                    if (_lastUrl != null) {
                                      await FileCabinet.togglBookmark(
                                        _pageTitle!,
                                        _lastUrl!,
                                      );
                                      setState(() {});
                                    }
                                  },
                                ),
                              ),
                            );
                          }
                          return const SizedBox(width: 34);
                        },
                      ),
                SizedBox(width: 20),
              ],
      ),
      body: Builder(
        builder: (context) {
          if (_lastUrl != null) {
            return WillPopScope(
              onWillPop: () async {
                if (await _controller?.canGoBack() == true)
                  _controller?.goBack();
                return false;
              },
              child: Stack(
                children: [
                  WebView(
                    javascriptMode: JavascriptMode.unrestricted,
                    userAgent:
                        'Mozilla/5.0 (Linux; Android 6.0; Nexus 5 Build/MRA58N) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/62.0.3202.94 Mobile Safari/537.36',
                    // initialize controller
                    onWebViewCreated: (controller) {
                      _controller = controller;

                      if (KB.getDataCabin(context).getFirstTimeSite())
                        _showSiteReaderFTDialog(context);
                    },

                    onPageStarted: (url) {
                      print(url);
                      _loading = true;
                      setState(() {});
                      updateCurl(url);
                    },

                    onPageFinished: (url) async {
                      // onload page
                      _pageData = _controller!.runJavascriptReturningResult(
                          "document.getElementsByTagName('html')[0].outerHTML;");

                      // reset states
                      _loading = false;
                      setState(() {});

                      // update states
                      updateCurl(url);
                      _pageTitle = await _controller?.getTitle();
                      setState(() {});

                      // check if book in bookmarks
                      if (await FileCabinet.updateBookmark(
                          _pageTitle!, _lastUrl!)) _showUpdateDialog(context);
                      setState(() {});
                    },

                    // recover last page on enter
                    initialUrl: _lastUrl,
                  ),

                  // kanji reader
                  if (_reading) KanjiReader(_pageData),

                  // transform button
                  Positioned(
                    bottom: 80,
                    right: 20,
                    child: Material(
                      borderRadius: BorderRadius.circular(45),
                      color: Theme.of(context).scaffoldBackgroundColor,
                      child: InkWell(
                          borderRadius: BorderRadius.circular(45),
                          onTap: _loading ? null : _transformPage,
                          child: Container(
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(45),
                              border: Border.all(
                                width: 2,
                                color: Theme.of(context).disabledColor,
                              ),
                            ),
                            child: _loading
                                ? SiteCPI()
                                : Icon(
                                    Icons.translate,
                                    size: 30,
                                  ),
                          )),
                    ),
                  )
                ],
              ),
            );
          }

          // case of no url
          else {
            return WillPopScope(
              onWillPop: () async {
                if (_lastSaveUrl != null)
                  setState(() {
                    _lastUrl = _lastSaveUrl;
                    _lastSaveUrl = null;
                  });
                return false;
              },
              child: NovelFinder(
                onSearchBook: (title, tags) => _buildBookSearchUrl(title, tags),
                onSearchWeb: (String? webSearch) => _buildSearchUrl(webSearch),
                currentUrl: _lastSaveUrl,
              ),
            );
          }
        },
      ),
    );
  }

  void _buildSearchUrl(String? title) async {
    String urlFinal;
    try {
      Uri uri = Uri.parse(title!);
      urlFinal = uri.toString();
    } catch (e) {
      String urlAdder = "";
      urlAdder += title ?? "";

      urlAdder += "+小説";

      urlFinal = "https://www.google.com/search?q=${urlAdder}";
    }

    setState(() => updateCurl(urlFinal));
  }

  void _buildBookSearchUrl(String? title, Map<String, int> tags) {
    setState(() => updateCurl(
          "https://yomou.syosetu.com/search.php?word=${title ?? ""}&notword=&genre=${tags.values.toList().join("-")}",
        ));
  }

  void _showUpdateDialog(BuildContext context) {
    // showModalBottomSheet(
    //   context: context,
    //   builder: (context) {
    //     return Text("updated");
    //   },
    // );
  }

  void _showSiteReaderFTDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => DialogBase(
        title: "Instruction #1\n",
        body: [
          "After finding a page to read,",
          " click on the Icon that looks like the one below!",
        ],
        child: Icon(
          Icons.translate,
          size: 30,
        ),
      ),
    );
  }

  void _transformPage() async {
    setState(() => _loading = true);
    await Future.delayed(Duration(milliseconds: 10));
    _reading = !_reading;
    setState(() => _loading = false);
  }
}
