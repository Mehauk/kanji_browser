import 'dart:async';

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

  bool _canEditDom = DataCabinet().canEditDom;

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

  void saveTabDetails(TabRecord tabDetails) {
    DataCabinet().lastID = tabDetails.id;
    DataCabinet().lastUrl = tabDetails.currentUrl;
    DataCabinet().lastHC = tabDetails.historyCount;
    DataCabinet().offset = tabDetails.offset;
  }

  void _onTabCreated(TabRecord tabDetails) async {
    setState(() => isNewTab = false);

    if (isFirstPage) {
      isFirstPage = false;
      saveTabDetails(tabDetails);
      _initControllers();
    } else {
      await FileCabinet.updateTab(tab.tabDetails);
      saveTabDetails(tabDetails);
      _sc.text = tabDetails.currentUrl;
      tab.changeTab(tabDetails);
    }
  }

  void _onTabSelected(TabRecord tabDetails) async {
    await FileCabinet.updateTab(tab.tabDetails);
    saveTabDetails(tabDetails);
    _sc.text = tabDetails.currentUrl;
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
              drawer: Drawer(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: EdgeInsets.only(
                            top: MediaQuery.of(context).padding.top,
                            bottom: 24),
                        child: const Column(
                          children: [
                            Icon(
                              Icons.settings_outlined,
                              color: darkMagenta,
                              size: 104,
                            ),
                            SizedBox(
                              height: 12,
                            ),
                            Text(
                              'Settings',
                              style: TextStyle(
                                fontSize: 28,
                                color: darkMagenta,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(
                        color: Colors.black45,
                      ),
                      ListTile(
                        leading: const Icon(Icons.construction),
                        title: const Text('Enable Translation'),
                        trailing: Switch(
                          activeColor: darkMagenta,
                          value: !_canEditDom,
                          onChanged: (bool value) {
                            setState(() => _canEditDom = !_canEditDom);
                            DataCabinet().canEditDom = _canEditDom;
                          },
                        ),
                        onTap: () {
                          setState(() => _canEditDom = !_canEditDom);
                          DataCabinet().canEditDom = _canEditDom;
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.refresh),
                        title: const Text('Refresh Page'),
                        onTap: tab.refresh,
                      ),
                    ],
                  ),
                ),
              ),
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
                              child: const SizedBox(
                                width: 26,
                                height: 30,
                                child: Icon(
                                  Icons.settings_outlined,
                                  color: darkMagenta,
                                ),
                              ),
                              onTap: () =>
                                  _scaffoldKey.currentState?.openDrawer(),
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
                          WebViewWidget(controller: tab.controller),
                          KanjiBreakdown(entry),
                        ],
                      ),
                    ),
                    if (isLoading)
                      const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient:
                              LinearGradient(colors: [slateBlue, darkMagenta]),
                        ),
                        child: SizedBox(
                          height: 3,
                          child: LinearProgressIndicator(
                              color: Colors.white,
                              backgroundColor: Colors.transparent),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
  }
}
