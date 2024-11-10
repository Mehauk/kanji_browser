import 'package:flutter/material.dart';
import 'package:kanji_browser/config/colors.dart';
import 'package:kanji_browser/screens/new_tab.dart';
import 'package:kanji_browser/screens/tabs.dart';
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
  bool isLoading = true;
  bool isNewTab = false;
  bool isFirstPage = true;

  final TextEditingController _sc = TextEditingController();

  late WebViewTab tab;

  @override
  void initState() {
    super.initState();
    isNewTab = DataCabinet().lastID == -1; // first launch

    if (!isNewTab) {
      isFirstPage = false;
      _initControllers();
    }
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
      print(tabDetails);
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
                            Expanded(
                                child: TopSearchBar(
                                    searchController: _sc,
                                    onSubmit: (url) => tab.loadPage(url))),
                            const SizedBox(width: 6),
                            InkWell(
                              onTap: () async {
                                final tabs = await FileCabinet.getTabs();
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
                                    final tabs = await FileCabinet.getTabs();
                                    if (tabs.isEmpty) {
                                      setState(() => isNewTab = true);
                                    } else {
                                      final idx = tabs
                                          .indexWhere((t) => t.id == tab.id);
                                      if (idx == -1) {
                                        _onTabSelected(tabs.last);
                                      }
                                    }
                                  });
                                }
                              },
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  border: Border.all(color: darkMagenta),
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(4)),
                                ),
                                child: const SizedBox(
                                    width: 30,
                                    height: 30,
                                    child: Center(child: Text("1"))),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(child: WebViewWidget(controller: tab.controller)),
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
