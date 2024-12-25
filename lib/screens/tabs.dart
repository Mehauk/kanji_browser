import 'dart:isolate';

import 'package:flutter/material.dart';
import 'package:kanji_browser/config/colors.dart';
import 'package:kanji_browser/config/js_injector_scripts.dart';
import 'package:kanji_browser/controllers.dart/selected_word_controller.dart';
import 'package:kanji_browser/models/dictionary_entry.dart';
import 'package:kanji_browser/utils/data_cabinet.dart';
import 'package:kanji_browser/utils/file_cabinet.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:webview_flutter/webview_flutter.dart';

final m = Mecab();
final Future<void> appInit = m.init("assets/ipadic", true);

class Tabs extends StatefulWidget {
  final int? tabId;
  final List<TabRecord> tabs;
  final void Function() onNewTabTriggered;
  final void Function(TabRecord) onTabSelected;
  const Tabs({
    super.key,
    required this.tabs,
    this.tabId,
    required this.onNewTabTriggered,
    required this.onTabSelected,
  });

  @override
  State<Tabs> createState() => _TabsState();
}

class _TabsState extends State<Tabs> {
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  final ScrollController _controller = ScrollController();
  GlobalKey? key;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToSelectedTab();
    });
  }

  void _scrollToSelectedTab() {
    final RenderBox? rb = key?.currentContext?.findRenderObject() as RenderBox?;
    if (rb != null) {
      final position = rb.localToGlobal(Offset.zero);
      final offset = position.dy;
      _controller.jumpTo(offset);
    }
  }

  void removeTab(TabRecord td) async {
    final index = widget.tabs.indexWhere((t) => t.id == td.id);
    widget.tabs.removeAt(index);
    _listKey.currentState?.removeItem(
      index,
      (c, anim) {
        return SlideTransition(
          position: anim.drive(
            Tween<Offset>(
              end: const Offset(0, 0),
              begin: const Offset(1.0, 0),
            ).chain(CurveTween(curve: Curves.easeOut)),
          ),
          child: FadeTransition(
            opacity: anim,
            child: _TabCard(
              td,
              widget.tabId ?? -1,
              onTabSelected: (_) {},
              onTabDeleted: (_) {},
            ),
          ),
        );
      },
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (BuildContext context) {
        Future.delayed(const Duration(seconds: 3)).then((_) {
          if (context.mounted) Navigator.pop(context);
        });
        return Dialog(
          alignment: Alignment.bottomCenter,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.black54,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 0.0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Tab Closed',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.0,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, -1);
                  },
                  child: const Text(
                    'Undo',
                    style: TextStyle(
                      color: Colors.cyanAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ).then((value) {
      if (value != -1) {
        FileCabinet.removeTab(td.id);
      } else {
        widget.tabs.insert(index, td);
        _listKey.currentState?.insertItem(index);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: AnimatedList(
          key: _listKey,
          initialItemCount: widget.tabs.length + 1,
          controller: _controller,
          itemBuilder: (context, index, anim) {
            if (index == widget.tabs.length) {
              return const SizedBox(height: 300);
            }

            final tab = widget.tabs[index];
            GlobalKey? key_;

            if (tab.id == widget.tabId) {
              key_ = GlobalKey();
              key = key_;
            }

            return _TabCard(
              tab,
              widget.tabId ?? -1,
              onTabSelected: widget.onTabSelected,
              onTabDeleted: removeTab,
              key: key_,
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () {
          widget.onNewTabTriggered();
          Navigator.pop(context);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _TabCard extends StatelessWidget {
  final void Function(TabRecord) onTabSelected;
  final void Function(TabRecord) onTabDeleted;
  const _TabCard(
    this.tab,
    this.selectedId, {
    super.key,
    required this.onTabSelected,
    required this.onTabDeleted,
  });

  final TabRecord tab;
  final int selectedId;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: (tab.id == selectedId) ? slateBlue : Colors.black12,
          width: 2.0,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: InkWell(
        onTap: () {
          if (selectedId != tab.id) onTabSelected(tab);
          Navigator.pop(context);
        },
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
                      tab.title,
                      style: const TextStyle(
                          fontSize: 20, overflow: TextOverflow.fade),
                      maxLines: 1,
                    ),
                    Text(
                      tab.currentUrl,
                      style:
                          const TextStyle(fontSize: 16, color: Colors.black45),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () => onTabDeleted(tab),
                child: const Icon(Icons.close, size: 24),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WebViewTab {
  int id;
  String currentUrl;
  String title = '';
  bool canProcessDom = true;
  bool scrollListnerSet = false;
  double offsetOverride = 0;

  final void Function(bool isLoad) isLoadingCallback;
  final void Function(String url) urlChangeCallback;

  TabRecord get tabDetails => (
        currentUrl: currentUrl,
        id: id,
        title: title,
        offset: DataCabinet().offset,
        historyCount: DataCabinet().lastHC
      );

  void changeTab(TabRecord tab) {
    offsetOverride = tab.offset;
    id = tab.id;
    currentUrl = tab.currentUrl;
    title = tab.title;
    refresh();
  }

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
  WebViewTab({
    required this.isLoadingCallback,
    required this.urlChangeCallback,
  })  : controller = WebViewController(),
        id = DataCabinet().lastID,
        currentUrl = DataCabinet().lastUrl {
    controller.setJavaScriptMode(JavaScriptMode.unrestricted);
    controller.setNavigationDelegate(
      NavigationDelegate(
        // onHttpError: (e) => print(e),
        // onWebResourceError: (e) => print(e),
        onPageStarted: (String url) {
          canProcessDom = true;
          isLoadingCallback(false);
          if (url.contains('www.google.com/')) {
            canProcessDom = false;
          } else {
            isLoadingCallback(true);
          }
          urlChangeCallback(url);
          if (currentUrl != url) {
            DataCabinet().offset = 0;
            DataCabinet().lastUrl = url;
            DataCabinet().lastHC += 1;
            currentUrl = url;
            selectedWordController.add(null);
          }
        },
        onProgress: (int progress) async {
          if (progress > 40 && canProcessDom) {
            canProcessDom = false;
            await editDom();
            title = (await controller.getTitle()) ?? '';
            FileCabinet.updateTab(tabDetails);
            if (offsetOverride != 0) {
              controller.scrollTo(0, offsetOverride.floor());
              offsetOverride = 0;
            }
            selectedWordController.add(DataCabinet().lastWord);
            isLoadingCallback(false);
          }
        },
      ),
    );
    controller.addJavaScriptChannel('Flutter',
        onMessageReceived: (message) async {
      final token = TokenNode(message.message);
      final DictionaryEntry entry = await DictionaryEntry.fromTokenNode(token);
      selectedWordController.add(entry);
    });
  }

  Future<void> editDom() async {
    final res = await controller.runJavaScriptReturningResult(extractPsScript)
        as String;

    await appInit;
    final ReceivePort p = ReceivePort();
    final iso = await Isolate.spawn(
        contructDomEditScript, (p: p.sendPort, s: res, m: m));

    final domEditScript = await p.first as String;
    iso.kill(priority: Isolate.immediate);
    p.close();

    await controller.runJavaScript(domEditScript);

    setScollListener();
  }

  void setScollListener() async {
    if (!scrollListnerSet) {
      scrollListnerSet = true;
      await controller.scrollTo(0, DataCabinet().offset.floor());
      controller.setOnScrollPositionChange((spc) {
        DataCabinet().offset = spc.y;
      });
    }
  }
}
