import 'package:flutter/material.dart';
import 'package:kanji_browser/config/colors.dart';
import 'package:kanji_browser/screens/tabs.dart';
import 'package:kanji_browser/utils/data_cabinet.dart';
import 'package:webview_flutter/webview_flutter.dart';

class BrowserScreen extends StatefulWidget {
  const BrowserScreen({super.key});

  @override
  BrowserScreenState createState() => BrowserScreenState();
}

class BrowserScreenState extends State<BrowserScreen> {
  bool isLoading = true;

  final TextEditingController _sc = TextEditingController(text: DataCabinet().lastUrl);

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
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (await tab.controller.canGoBack()) tab.controller.goBack();
      },
      child: Scaffold(
        backgroundColor: ghostWhite,
        body: SafeArea(
          child: Column(
            children: [
              SizedBox(
                height: 37,
                child: Padding(
                  padding: const EdgeInsets.only(left: 6, right: 6, top: 6, bottom: 1),
                  child: Row(
                    children: [
                      Expanded(child: SearchBar(searchController: _sc, onSubmit: (url) => tab.loadPage(url))),
                      const SizedBox(width: 6),
                      InkWell(
                        onTap: () => showDialog(context: context, builder: (context) => Tabs(currentTab: tab)),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: darkMagenta),
                            borderRadius: const BorderRadius.all(Radius.circular(4)),
                          ),
                          child: const SizedBox(width: 30, height: 30, child: Center(child: Text("1"))),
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
                    gradient: LinearGradient(colors: [slateBlue, darkMagenta]),
                  ),
                  child: SizedBox(
                    height: 3,
                    child: LinearProgressIndicator(color: Colors.white, backgroundColor: Colors.transparent),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class SearchBar extends StatelessWidget {
  final TextEditingController searchController;
  final void Function(String) onSubmit;

  static const border = OutlineInputBorder(
    borderSide: BorderSide(color: darkMagenta),
    borderRadius: BorderRadius.all(Radius.circular(8)),
  );

  const SearchBar({
    super.key,
    required this.onSubmit,
    required this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: searchController,
      decoration: const InputDecoration(
        hintText: 'Search or paste a URL',
        filled: true,
        fillColor: Colors.white,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        contentPadding: EdgeInsets.symmetric(horizontal: 6),
      ),
      onSubmitted: onSubmit,
    );
  }
}
