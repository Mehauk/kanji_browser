import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:kanji_browser/config/colors.dart';
import 'package:kanji_browser/controllers.dart/selected_word_controller.dart';
import 'package:kanji_browser/models/dictionary_entry.dart';
import 'package:kanji_browser/screens/new_tab.dart';
import 'package:kanji_browser/screens/tabs.dart';
import 'package:kanji_browser/ui/kanji_breakdown.dart';
import 'package:kanji_browser/ui/search_bar.dart';
import 'package:kanji_browser/utils/data_cabinet.dart';
import 'package:kanji_browser/utils/file_cabinet.dart';
import 'package:kanji_browser/utils/vertical_drag_r.dart';
import 'package:webview_flutter/webview_flutter.dart';

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  BrowserScreenState createState() => BrowserScreenState();
}

class BrowserScreenState extends State<BrowserScreen> {
  DictionaryEntry? entry;
  StreamSubscription? sub;

  bool isLoading = true;
  bool isNewTab = false;
  bool isFirstPage = true;

  final TextEditingController _sc = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late WebViewTab tab;

  @override
  void initState() {
    super.initState();
    isNewTab = DataCabinet().lastID == -1; // first launch

    if (!isNewTab) {
      isFirstPage = false;
      _initControllers();
    }

    sub = selectedWordController.stream.listen((entry_) {
      DataCabinet().lastWord = entry_?.toString();
      setState(() => entry = entry_);
    });
  }

  @override
  void dispose() {
    sub?.cancel();
    super.dispose();
  }

  void _initControllers() {
    _sc.text = DataCabinet().lastUrl;
    tab = WebViewTab(
      isLoadingCallback: (isLoad) => setState(() => isLoading = isLoad),
      urlChangeCallback: (url) => _sc.text = url,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => tab.refresh());
  }

  void _onTabCreated(TabRecord tabDetails) async {
    setState(() => isNewTab = false);

    if (isFirstPage) {
      isFirstPage = false;
      DataCabinet.saveTabDetails(tabDetails);
      _initControllers();
    } else {
      await FileCabinet.updateTab(tab.tabDetails);
      DataCabinet.saveTabDetails(tabDetails);
      _sc.text = tabDetails.currentUrl;
      tab.changeTab(tabDetails);
    }
  }

  void _onTabSelected(TabRecord tabDetails) async {
    await FileCabinet.updateTab(tab.tabDetails);
    DataCabinet.saveTabDetails(tabDetails);
    _sc.text = tabDetails.currentUrl;
    isNewTab = false;
    tab.changeTab(tabDetails);
  }

  @override
  Widget build(BuildContext context) {
    return isNewTab
        ? NewTab(onCreate: _onTabCreated, onTabSelected: _onTabSelected)
        : PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) async {
              if (await tab.controller.canGoBack()) {
                // the change in page will add 1 to hc so remove 2 to go back 1.
                DataCabinet().lastHC -= 2;
                tab.controller.goBack();
              }
            },
            child: Scaffold(
              key: _scaffoldKey,
              backgroundColor: ghostWhite,
              body: SafeArea(
                child: Column(
                  children: [
                    SizedBox(
                      height: 37,
                      child: Padding(
                        padding: const EdgeInsets.only(
                            left: 6, right: 6, top: 6, bottom: 1),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: tab.refresh,
                              child: const SizedBox(
                                width: 26,
                                height: 30,
                                child: Icon(
                                  Icons.refresh,
                                  color: darkMagenta,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                                child: TopSearchBar(
                                    searchController: _sc,
                                    onSubmit: (url) => tab.loadPage(url))),
                            const SizedBox(width: 6),
                            FutureBuilder(
                              future: FileCabinet.getTabs(),
                              builder: (context, snap) {
                                if (snap.hasData) {
                                  final tabs = snap.data!;
                                  return InkWell(
                                    onTap: () async {
                                      if (context.mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (context) => Tabs(
                                            tabs: tabs,
                                            tabId: tab.id,
                                            onNewTabTriggered: () => setState(
                                              () => isNewTab = true,
                                            ),
                                            onTabSelected: _onTabSelected,
                                          ),
                                        ).then((_) async {
                                          final tabs =
                                              await FileCabinet.getTabs();
                                          if (tabs.isEmpty) {
                                            setState(() => isNewTab = true);
                                          } else {
                                            final idx = tabs.indexWhere(
                                                (t) => t.id == tab.id);
                                            if (idx == -1) {
                                              _onTabSelected(tabs.last);
                                            }
                                          }
                                        });
                                      }
                                    },
                                    child: TabsButton(
                                      '${snap.data!.length}',
                                    ),
                                  );
                                } else {
                                  return const TabsButton('');
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Stack(
                        children: [
                          WebViewWidget(
                            controller: tab.controller,
                            gestureRecognizers: {
                              Factory(() => VerticalDragR2()
                                ..pullDownCallBack = () {
                                  tab.controller.getScrollPosition().then((v) {
                                    if (v.dy == 0.0) {
                                      if (DataCabinet().offset != 0.0) {
                                        DataCabinet().offset = 0.0;
                                        return;
                                      }
                                      tab.refresh();
                                    }
                                  });
                                })
                            },
                          ),
                          if (!isLoading) KanjiBreakdown(entry),
                          if (isLoading)
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                    colors: [slateBlue, darkMagenta]),
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    blurRadius: entry == null
                                        ? 2.0
                                        : 5.0, // Spread of the shadow
                                    offset: Offset(0, entry == null ? 5.0 : 12),
                                    spreadRadius:
                                        0, // Optional: spread of the shadow
                                  ),
                                ],
                              ),
                              child: const SizedBox(
                                height: 4,
                                child: LinearProgressIndicator(
                                    color: Colors.white,
                                    backgroundColor: Colors.transparent),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
  }
}
