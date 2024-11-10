import 'package:flutter/material.dart';
import 'package:kanji_browser/config/colors.dart';
import 'package:kanji_browser/screens/tabs.dart';
import 'package:kanji_browser/ui/search_bar.dart';
import 'package:kanji_browser/utils/file_cabinet.dart';

class NewTab extends StatelessWidget {
  final void Function(TabRecord tab) onCreate;
  final void Function(TabRecord tab) onTabSelected;
  const NewTab({
    super.key,
    required this.onCreate,
    required this.onTabSelected,
  });

  void createTabFromSearch(String url) async {
    final String url_;

    if (Uri.parse(url).isAbsolute) {
      url_ = url;
    } else {
      url_ = 'https://www.google.com/search?q=$url';
    }

    final tab = await FileCabinet.insertTab(currentUrl: url_, title: 'Search');

    onCreate(tab);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, __) {
        // GO BAcK TO LAST TaB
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(width: 36),
                      const Expanded(child: SizedBox()),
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
                                      onNewTabTriggered: () {},
                                      onTabSelected: onTabSelected,
                                    ),
                                  );
                                }
                              },
                              child: TabsButton('${snap.data!.length}'),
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
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TopSearchBar(onSubmit: createTabFromSearch),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
