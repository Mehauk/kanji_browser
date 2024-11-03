import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:kanji_browser/models/dictionary_entry.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:webview_flutter/webview_flutter.dart';

final m = Mecab();
final Future<void> appInit = m.init("assets/ipadic", true);

void main() async {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: BrowserScreen(),
    );
  }
}

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  BrowserScreenState createState() => BrowserScreenState();
}

class BrowserScreenState extends State<BrowserScreen> {
  List<WebViewTab> tabs = [];
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Add an initial tab
    addTab('https://ncode.syosetu.com/n0250js/1/');
  }

  void addTab(String url) {
    setState(() {
      tabs.add(WebViewTab(url: url));
      currentIndex = tabs.length - 1; // Switch to the new tab
    });
  }

  void switchTab(int index) {
    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Multi-Tab Browser'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => addTab('https://ncode.syosetu.com/n0250js/1/'),
          ),
        ],
      ),
      body: currentIndex < tabs.length
          ? WebViewWidget(controller: tabs[currentIndex].controller)
          : const Center(child: Text('No tabs open')),
      bottomNavigationBar: tabs.length > 1
          ? BottomNavigationBar(
              items: List.generate(tabs.length, (index) {
                return BottomNavigationBarItem(
                  icon: const Icon(Icons.tab),
                  label: 'Tab ${index + 1}',
                );
              }),
              currentIndex: currentIndex,
              onTap: switchTab,
            )
          : null,
    );
  }
}

class WebViewTab {
  String url;
  WebViewController controller = WebViewController();
  WebViewTab({required this.url}) {
    controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    controller.setNavigationDelegate(
      NavigationDelegate(
        onProgress: (int progress) async {
          if (progress == 100) {
            String stickyHeaderScript = """
            var stickyElement = document.getElementById('stickyCurrentWord');
            if (!stickyElement) {
            stickyElement = document.createElement('div');
            stickyElement.id = 'stickyCurrentWord';
            stickyElement.style.position = 'sticky';
            stickyElement.style.top = '0';
            stickyElement.style.height = '60px'; // Set a fixed height
            stickyElement.style.overflowY = 'auto'; // Enable vertical scrolling
            stickyElement.style.backgroundColor = 'white'; // Adjust as needed
            stickyElement.style.padding = '10px';
            stickyElement.style.boxShadow = '0 2px 5px rgba(0,0,0,0.1)'; // Optional shadow
            stickyElement.style.zIndex = '1000'; // Ensure it's on top
            document.body.insertBefore(stickyElement, document.body.firstChild);
            }
            """;
            await controller.runJavaScript(stickyHeaderScript);

            String extractPsScript = """
            var paragraphs = document.getElementsByTagName('p');
            var textArray = [];
            for (var i = 0; i < paragraphs.length; i++) {
            textArray.push(paragraphs[i].innerText);
            }
            JSON.stringify(textArray) 
            """;
            final res = await controller
                .runJavaScriptReturningResult(extractPsScript) as String;

            await appInit;
            final ReceivePort p = ReceivePort();
            final iso = await Isolate.spawn(iP, (p: p.sendPort, s: res, m: m));

            final domEditScript = await p.first as String;
            iso.kill(priority: Isolate.immediate);
            p.close();

            await controller.runJavaScript(domEditScript);
          }
        },
      ),
    );
    controller.addJavaScriptChannel('Flutter',
        onMessageReceived: (message) async {
      final token = TokenNode(message.message);
      final DictionaryEntry entry = await DictionaryEntry.fromTokenNode(token);
      final word = jsonEncode(entry.toMap());
      controller.runJavaScript(
        """
      console.log(JSON.stringify($word)); // Print token value to console
      var stickyElement = document.getElementById('stickyCurrentWord');
      stickyElement.innerText = 'Current Word: ' + JSON.stringify($word);
      """,
      );
    });
    controller.loadRequest(Uri.parse(url));
  }
}

iP(({SendPort p, String s, Mecab m}) details) {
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
        span.innerText = word.s + ' '; // Add a space for separation
      }
      span.style.cursor = 'pointer'; // Change cursor to pointer
      span.style.fontWeight = 'bold'; // Set font weight to bold
      span.style.fontSize = '20px'; // Set font size (adjust as needed)
      span.onclick = function() {
        Flutter.postMessage(word.s + "\t" + word.f.join(','));
      };
      paragraphs[i].appendChild(span); // Append the span to the paragraph
    });
  }
  """;

  details.p.send(editDomScript);
}
