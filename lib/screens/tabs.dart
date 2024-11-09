import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:kanji_browser/config/js_injector_scripts.dart';
import 'package:kanji_browser/models/dictionary_entry.dart';
import 'package:kanji_browser/utils/data_cabinet.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:webview_flutter/webview_flutter.dart';

final m = Mecab();
final Future<void> appInit = m.init("assets/ipadic", true);

class Tabs extends StatelessWidget {
  final WebViewTab currentTab;
  const Tabs({super.key, required this.currentTab});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            TabCard(currentTab: currentTab),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () => print(1),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TabCard extends StatelessWidget {
  const TabCard({
    super.key,
    required this.currentTab,
  });

  final WebViewTab currentTab;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentTab.title,
                    style: const TextStyle(fontSize: 20, overflow: TextOverflow.fade),
                    maxLines: 1,
                  ),
                  Text(
                    currentTab.currentUrl,
                    style: const TextStyle(fontSize: 16, color: Colors.black45),
                    maxLines: 1,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const InkWell(child: Icon(Icons.close, size: 24)),
          ],
        ),
      ),
    );
  }
}

class WebViewTab {
  String currentUrl;
  String title = '';
  bool canProcessDom = true;
  bool processingDom = false;
  bool scrollListnerSet = false;

  final void Function(bool isLoad) isLoadingCallback;

  void loadPage(String url) {
    if (url == currentUrl || url == '') return;

    if (Uri.parse(url).isAbsolute) {
      controller.loadRequest(Uri.parse(url));
    } else {
      controller.loadRequest(Uri.parse('https://www.google.com/search?q=$url'));
    }
  }

  void refresh() => controller.loadRequest(Uri.parse(currentUrl));

  final WebViewController controller;
  WebViewTab({required this.currentUrl, required this.isLoadingCallback}) : controller = WebViewController() {
    controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    controller.setNavigationDelegate(
      NavigationDelegate(
        onPageStarted: (String url) {
          isLoadingCallback(true);
          if (currentUrl != url) {
            DataCabinet().offset = 0;
            DataCabinet().lastUrl = url;
            currentUrl = url;
          }
        },
        onProgress: (int progress) {
          if (progress == 100 && canProcessDom) editDom();
        },
        onPageFinished: (String _) async {
          canProcessDom = true;
          setScollListener();
          title = (await controller.getTitle()) ?? '';
          isLoadingCallback(false);
        },
      ),
    );
    controller.addJavaScriptChannel('Flutter', onMessageReceived: (message) async {
      final token = TokenNode(message.message);
      final DictionaryEntry entry = await DictionaryEntry.fromTokenNode(token);
      controller.runJavaScript(createEntryToDomScript(entry));
    });
  }

  void setScollListener() async {
    if (scrollListnerSet) return;
    scrollListnerSet = true;
    await controller.scrollTo(0, DataCabinet().offset.floor());
    controller.setOnScrollPositionChange((spc) => DataCabinet().offset = spc.y);
  }

  void editDom() async {
    processingDom = true;
    canProcessDom = false;

    final res = await controller.runJavaScriptReturningResult(extractPsScript) as String;

    await appInit;
    final ReceivePort p = ReceivePort();
    final iso = await Isolate.spawn(contructDomEditScript, (p: p.sendPort, s: res, m: m));

    final domEditScript = await p.first as String;
    iso.kill(priority: Isolate.immediate);
    p.close();

    await controller.runJavaScript(domEditScript);
    processingDom = false;

    if (canProcessDom) setScollListener();
  }
}
