import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:webview_flutter/webview_flutter.dart';

final m = Mecab();
final Future<void> mInit = m.init("assets/ipadic", true);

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
            stickyElement.style.backgroundColor = 'white'; // Adjust as needed
            stickyElement.style.padding = '10px';
            stickyElement.style.boxShadow = '0 2px 5px rgba(0,0,0,0.1)'; // Optional shadow
            stickyElement.style.zIndex = '1000'; // Ensure it's on top
            document.body.insertBefore(stickyElement, document.body.firstChild);
            }
            """;
            await controller.runJavaScript(stickyHeaderScript);

            String script = """
            var paragraphs = document.getElementsByTagName('p');
            var textArray = [];
            for (var i = 0; i < paragraphs.length; i++) {
            textArray.push(paragraphs[i].innerText);
            }
            JSON.stringify({d:textArray}) 
            """;
            final result =
                await controller.runJavaScriptReturningResult(script);
            final s = List<String>.from(
                json.decode(json.decode(result as String))['d']);

            for (var i = 0; i < s.length; i++) {
              await mInit;
              final s2 = m.parse(s[i]);
              s2.removeLast();
              String script2 = """
              var paragraphs = document.getElementsByTagName('p');
              paragraphs[$i].innerText = '';
              var listNodes = ${s2.map((e) => '{s: "${e.surface}", d: ${jsonEncode(e.features)}}').toList()};
              listNodes.forEach(function(word) {
              var span = document.createElement('span');
              span.innerText = word.s + ' '; // Add a space for separation
              span.style.cursor = 'pointer'; // Change cursor to pointer
              span.style.fontWeight = 'bold'; // Set font weight to bold
              span.style.fontSize = '20px'; // Set font size (adjust as needed)
              span.onclick = function() {
                console.log(JSON.stringify(word)); // Print token value to console
                var stickyElement = document.getElementById('stickyCurrentWord');
                stickyElement.innerText = 'Current Word: ' + JSON.stringify(word);
              };
              paragraphs[$i].appendChild(span); // Append the span to the paragraph
              });
              """;
              await controller.runJavaScript(script2);
            }
          }
        },
        onHttpError: (HttpResponseError error) {},
        onWebResourceError: (WebResourceError error) {},
        onNavigationRequest: (NavigationRequest request) {
          if (request.url.startsWith('https://www.youtube.com/')) {
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ),
    );
    controller.loadRequest(Uri.parse(url));
  }
}
