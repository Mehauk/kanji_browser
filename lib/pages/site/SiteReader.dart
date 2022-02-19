import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:http/http.dart' as http;

import '../Home.dart';

class SiteReader extends StatefulWidget {
  final String url;
  final ValueChanged<Future<String>> doc;
  final ValueChanged<String> urlChange;
  final ValueChanged<String?> titleC;
  final ValueChanged<bool> buttonClose;
  const SiteReader({
    Key? key,
    required this.url,
    required this.doc,
    required this.urlChange,
    required this.buttonClose,
    required this.titleC,
  }) : super(key: key);

  @override
  SiteReaderState createState() => SiteReaderState();
}

class SiteReaderState extends State<SiteReader> {
  String url = '';
  Future<String>? concoction;
  WebViewController? controller;
  SharedPreferences? temPref;
  Timer? timer;
  String? cookies;

  Future<String> readJS(String urx) async {
    http.Response joke = await http.get(Uri.parse(urx), headers: {
      HttpHeaders.cookieHeader: cookies!.replaceAll('"', ''),
    });
    String html = joke.body;
    return html;
  }

  void dragEnd() async {
    try {
      int done = await controller!.getScrollY();
      temPref?.setInt('SiteY', done);
    } catch (e) {}
  }

  void savePage() async {
    cookies = await controller!.evaluateJavascript('document.cookie');
    String? lastUrl = await controller!.currentUrl();
    HomePState.scrollOld = 0.0;
    widget.doc(readJS(lastUrl!));
    widget.urlChange(lastUrl);
    HomePState.of(context)?.url = lastUrl;
    temPref?.setString('lastUrl', lastUrl);
    temPref?.setDouble("offSet", 0.0);
    print(temPref?.getDouble("offSet"));
  }

  void getTitle() async {
    widget.titleC(await controller?.getTitle());
  }

  @override
  void initState() {
    super.initState();
    var temper = HomePState.of(context);
    temper!.didSearch1.addListener(() {
      String tempo = temper.url;
      if (tempo.contains("https://")) {
        controller?.loadUrl(tempo);
      } else {
        controller?.loadUrl('https://www.google.com/search?q=' + tempo);
      }
    });
    temper.gF.addListener(() {
      controller?.goForward();
    });
    temper.gB.addListener(() {
      controller?.goBack();
    });
    temper.gBK.addListener(() {
      String? tempo = temper.currentBookmark;
      controller?.loadUrl(tempo);
    });
    temper.gR.addListener(() {
      controller?.reload();
    });

    if (Platform.isAndroid) WebView.platform = SurfaceAndroidWebView();
    temPref = temper.prefs;
    if (widget.url.contains("https://")) {
      url = widget.url;
    } else {
      url = 'https://www.google.com/search?q=' + widget.url;
    }
    // timer = Timer.periodic(Duration(seconds: 5), (timer) {
    //   dragEnd();
    // });
  }

  @override
  void dispose() {
    var temper = HomePState.of(context);
    temper?.didSearch1.dispose();
    temper?.gF.dispose();
    temper?.gB.dispose();
    temper?.gBK.dispose();
    timer!.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: WillPopScope(
        child: WebView(
          initialUrl: url,
          javascriptMode: JavascriptMode.unrestricted,
          onWebViewCreated: (WebViewController controller1) {
            controller = controller1;
          },
          onPageFinished: (_) {
            savePage();
            getTitle();
            dragEnd();
          },
          onPageStarted: (_) {
            widget.titleC(null);
            widget.buttonClose(true);
          },
        ),
        onWillPop: () {
          try {
            if (HomePState.of(context)?.pageIdex == 3 &&
                !HomePState.of(context)!.isReading) {
              controller?.goBack();
            }
          } catch (_) {}
          return Future.value(false);
        },
      ),
    );
  }
}
