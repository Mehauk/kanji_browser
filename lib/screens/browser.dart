import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:kanji_browser/models/dictionary_entry.dart';
import 'package:kanji_browser/utils/data_cabinet.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:webview_flutter/webview_flutter.dart';

final m = Mecab();
final Future<void> appInit = m.init("assets/ipadic", true);

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  BrowserScreenState createState() => BrowserScreenState();
}

class BrowserScreenState extends State<BrowserScreen> {
  bool isLoading = true;
  late WebViewTab tab = WebViewTab(
    currentUrl: DataCabinet().lastUrl,
    isLoadingCallback: (isLoad) => setState(() => isLoading = isLoad),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => tab.refresh());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 30,
              child: Row(
                children: [
                  Expanded(child: SearchBar(onSubmit: (url) => tab.loadPage(url))),
                ],
              ),
            ),
            Expanded(child: WebViewWidget(controller: tab.controller)),
            if (isLoading)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF6a5acd), Color(0xFF8b008b)]),
                ),
                child: SizedBox(
                  height: 3,
                  child: LinearProgressIndicator(color: Colors.white, backgroundColor: Colors.transparent),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class WebViewTab {
  String currentUrl;
  bool canProcessDom = true;
  bool processingDom = false;
  bool scrollListnerSet = false;

  final void Function(bool isLoad) isLoadingCallback;

  void loadPage(String url) {
    if (Uri.parse(url).isAbsolute) {
      controller.loadRequest(Uri.parse(url));
    } else {
      controller.loadRequest(Uri.parse('https://www.google.com/search?q=$url'));
    }
  }

  void refresh() => loadPage(currentUrl);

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
        onPageFinished: (String _) {
          canProcessDom = true;
          setScollListener();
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

    String extractPsScript = """
            var paragraphs = document.getElementsByTagName('p');
            var textArray = [];
            for (var i = 0; i < paragraphs.length; i++) {
            textArray.push(paragraphs[i].innerText);
            }
            JSON.stringify(textArray) 
            """;
    final res = await controller.runJavaScriptReturningResult(extractPsScript) as String;

    await appInit;
    final ReceivePort p = ReceivePort();
    final iso = await Isolate.spawn(_contructDomEditScript, (p: p.sendPort, s: res, m: m));

    final domEditScript = await p.first as String;
    iso.kill(priority: Isolate.immediate);
    p.close();

    await controller.runJavaScript(domEditScript);
    processingDom = false;

    if (canProcessDom) setScollListener();
  }
}

const stickyHeaderScript = """
  var stickyElement = document.getElementById('stickyCurrentWord0011992');
  if (!stickyElement) {
    stickyElement = document.createElement('div');
    stickyElement.id = 'stickyCurrentWord0011992';
    stickyElement.style.position = 'sticky';
    stickyElement.style.top = '0';
    stickyElement.style.overflowY = 'scroll'; // Enable vertical scrolling
    stickyElement.style.backgroundColor = 'white'; // Adjust as needed
    stickyElement.style.padding = '8px 8px 0px 8px';
    stickyElement.style.boxShadow = '0 4px 15px rgba(0, 0, 0, 0.3)'; // Optional shadow
    stickyElement.style.zIndex = '1000'; // Ensure it's on top
    stickyElement.style.display = 'flex';
    stickyElement.style.alignItems = 'center';
    stickyElement.style.flexDirection = 'column';
    stickyElement.style.gap = '1px';
    stickyElement.style.backgroundColor = 'ghostwhite';

    stickyElement.onclick = function() {
      stickyElement.remove()
    };

    document.body.insertBefore(stickyElement, document.body.firstChild);
  }
  """;

const arrow = """
var arr = document.createElement('div');
arr.style.display = 'inline-block';
arr.style.padding = '3px';
arr.style.margin = '6px 0px 1px 0px';
arr.style.border = 'solid slategray';
arr.style.borderWidth = '0 3px 3px 0';
arr.style.transform = 'rotate(-135deg)';
stickyElement.appendChild(arr);
""";

_contructDomEditScript(({SendPort p, String s, Mecab m}) details) {
  final paragraphs = List<String>.from(json.decode(json.decode(details.s)));

  List<List<Map<String, dynamic>>> tokensPerParapgraph = [];
  for (var i = 0; i < paragraphs.length; i++) {
    final tokens = details.m.parse(paragraphs[i]);
    tokensPerParapgraph.add(
      tokens.map((e) => {"s": e.surface, "f": e.features}).toList(),
    );
  }
  final editDomScript = """
  var paragraphs = document.getElementsByTagName('p');
  
  var tokensPP = ${jsonEncode(tokensPerParapgraph)};
  for (let i = 0; i < tokensPP.length; i++) {
    paragraphs[i].innerText = '';
    var listNodes = tokensPP[i];
    listNodes.forEach(function(word) {
      var span = document.createElement('span');
      if (word.s == 'EOS') {
        span.innerText = ' '
      } else {
        span.innerText = word.s + ''; // Add a space for separation
        span.onclick = function() {
          Flutter.postMessage(word.s + "\t" + word.f.join(','));
        };
      }
      span.style.cursor = 'pointer'; // Change cursor to pointer
      span.style.fontSize = '24px'; // Set font size (adjust as needed)
     
      paragraphs[i].appendChild(span); // Append the span to the paragraph
    });
  }

  $stickyHeaderScript

  var midiv = document.createElement('div');
  midiv.style.textAlign = 'center';
  ${textAdder(text: "Click on a Japanese word to get started!", color: 'black', parent: 'midiv')}

  stickyElement.appendChild(midiv);

  $arrow
  """;

  details.p.send(editDomScript);
}

String textAdder({
  required String text,
  required String parent,
  String color = 'black',
  int fontSize = 24,
  String padding = '0px',
  String type = 'span',
}) {
  var s = [];
  s.add("var spaner = document.createElement('span');");
  s.add("spaner.style.color = '$color';");
  s.add("spaner.style.fontSize = '${fontSize}px';");
  s.add("spaner.style.padding = '$padding';");
  s.add("spaner.innerText = '$text';");
  s.add("$parent.appendChild(spaner);");
  return s.join("\n");
}

String createEntryToDomScript(DictionaryEntry entry) {
  List<String> scriptBuilder = [
    stickyHeaderScript,
    "var stickyElement = document.getElementById('stickyCurrentWord0011992');",
    "stickyElement.replaceChildren([]);",
  ];
  bool color = false;

  scriptBuilder.add("var pTop = document.createElement('div');");
  scriptBuilder.add("var pBot = document.createElement('div');");
  scriptBuilder.add("var pMean = document.createElement('div');");
  scriptBuilder.add("pMean.style.textAlign = 'center';");

  for (var i = 0; i < entry.letters.length; i++) {
    if (entry.letters[i] != entry.sounds[i]) {
      color = !color;
      scriptBuilder.add(textAdder(
          text: entry.letters[i], color: color ? 'darkmagenta' : 'darkslateblue', parent: 'pTop', fontSize: 26));
      scriptBuilder
          .add(textAdder(text: entry.sounds[i], color: color ? 'darkmagenta' : 'darkslateblue', parent: 'pBot'));
    } else {
      scriptBuilder.add(textAdder(text: entry.letters[i], parent: 'pTop', fontSize: 26));
      scriptBuilder.add(textAdder(text: entry.sounds[i], parent: 'pBot'));
    }
  }

  scriptBuilder.add(textAdder(text: entry.meanings.join("; "), parent: 'pMean', fontSize: 18));

  scriptBuilder.add('stickyElement.appendChild(pTop);');
  scriptBuilder.add('stickyElement.appendChild(pBot);');
  scriptBuilder.add('stickyElement.appendChild(pMean);');

  for (var k in entry.kanjis) {
    scriptBuilder.add("var kb0 = document.createElement('div');");
    scriptBuilder.add("kb0.style.width = '100%';");
    scriptBuilder.add("kb0.style.display = 'flex';");
    scriptBuilder.add("kb0.style.alignItems = 'center';");
    scriptBuilder.add("kb0.style.border = '1px solid';");

    scriptBuilder.add(textAdder(text: k.kanji, parent: 'kb0', fontSize: 26, padding: '2px'));

    scriptBuilder.add("var kb1 = document.createElement('div');");
    scriptBuilder.add("kb1.style.display = 'flex';");
    scriptBuilder.add("kb1.style.flexDirection = 'column';");
    scriptBuilder.add("kb1.style.marginLeft = '4px';");
    scriptBuilder.add("kb1.style.width = '100%';");
    scriptBuilder.add("kb1.style.height = '100%';");

    scriptBuilder.add("var kbON = document.createElement('div');");
    scriptBuilder.add("kbON.style.display = 'flex';");
    scriptBuilder.add(textAdder(text: 'ON', parent: 'kbON', fontSize: 16));
    scriptBuilder.add(textAdder(text: '_', parent: 'kbON', fontSize: 16, padding: '0 10px 0 0', color: 'white'));
    scriptBuilder.add(textAdder(text: k.onReading.join('; '), parent: 'kbON', fontSize: 16, type: 'div'));
    scriptBuilder.add('kb1.appendChild(kbON);');

    scriptBuilder.add("var kbKUN = document.createElement('div');");
    scriptBuilder.add("kbKUN.style.display = 'flex';");
    scriptBuilder.add("kbKUN.style.borderTop = '1px solid';");
    scriptBuilder.add(textAdder(text: 'KUN', parent: 'kbKUN', fontSize: 16, padding: '0 10px 0 0', type: 'span'));
    scriptBuilder.add(textAdder(text: k.kunReadings.join('; '), parent: 'kbKUN', fontSize: 16, type: 'div'));
    scriptBuilder.add("kbKUN.style.borderBottom = '1px solid';");
    scriptBuilder.add('kb1.appendChild(kbKUN);');

    scriptBuilder.add("var kbMEAN = document.createElement('div');");
    scriptBuilder.add("kbMEAN.style.display = 'flex';");
    scriptBuilder.add(textAdder(text: 'ENG', parent: 'kbMEAN', fontSize: 16, padding: '0 10px 0 0', type: 'span'));
    scriptBuilder.add(textAdder(text: k.meanings.join('; '), parent: 'kbMEAN', fontSize: 16, type: 'div'));
    scriptBuilder.add('kb1.appendChild(kbMEAN);');

    scriptBuilder.add('kb0.appendChild(kb1);');
    scriptBuilder.add('stickyElement.appendChild(kb0);');
  }

  scriptBuilder.add(arrow);

  return scriptBuilder.join('\n');
}

class SearchBar extends StatelessWidget {
  final void Function(String) onSubmit;

  const SearchBar({
    super.key,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      decoration: const InputDecoration(
        hintText: 'Search',
        border: OutlineInputBorder(gapPadding: 0),
        contentPadding: EdgeInsets.symmetric(horizontal: 6),
      ),
      onSubmitted: onSubmit,
    );
  }
}
