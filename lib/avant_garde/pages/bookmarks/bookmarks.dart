import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/avant_garde/navigation/compass.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/progress_indicator.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';
import 'package:kanji_browser/config/config.dart';
import 'package:translator/translator.dart';

class Bookmarks extends StatefulWidget {
  const Bookmarks({super.key});

  @override
  State<Bookmarks> createState() => _BookmarksState();
}

class _BookmarksState extends State<Bookmarks> {
  Future<List<String>> bookmarks = FileCabinet.readBookmarks();

  // ads
  BannerAd? _bad;

  void _deleteBookmark(String data) async {
    final List<String> parts = data.split(FileCabinet.BM_SEP);
    final String title = parts[0];
    final String url = parts[1];
    await FileCabinet.togglBookmark(title, url);
    bookmarks = FileCabinet.readBookmarks();
    setState(() {});
  }

  void _goToBookmark(String url) {
    KB.getDataCabin(context).setLastUrl(url);
    Compass.of(context)?.togglePage(3);
  }

  void _initAds() {
    _bad = BannerAd(
      size: AdSize.largeBanner,
      adUnitId: AdvertRepository.bannerAdID,
      listener: AdvertRepository.bannerListner,
      request: const AdRequest(),
    )..load();
  }

  @override
  void initState() {
    _initAds();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.bookmarks),
            const SizedBox(width: 5),
            const Heading("BookMarks")
          ],
        ),
      ),
      body: Center(
        child: Container(
          padding: EdgeInsets.all(8),
          constraints: BoxConstraints(maxWidth: Configuration.MAX_WIDTH),
          child: FutureBuilder<List<String>?>(
            future: bookmarks,
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return Column(
                  children: [
                    Expanded(
                      child: (snapshot.data!.length == 0)
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  const Icon(
                                    Icons.book,
                                    size: 80,
                                  ),
                                  const SizedBox(height: 10),
                                  const Titler("Empty"),
                                ],
                              ),
                            )
                          : ListView(
                              children: [
                                ...snapshot.data!.toBookmarks(
                                  _goToBookmark,
                                  _deleteBookmark,
                                ),
                              ],
                            ),
                    ),
                    if (KB.of(context).enableAds)
                      SizedBox(height: 100, child: AdWidget(ad: _bad!)),
                    const SizedBox(height: 80),
                  ],
                );
              }

              return const CenteredCPI();
            },
          ),
        ),
      ),
    );
  }
}

class Bookmark extends StatelessWidget {
  final String data;
  final void Function(String) deleter;
  final void Function(String) goToUrl;
  const Bookmark(this.data,
      {super.key, required this.goToUrl, required this.deleter});

  @override
  Widget build(BuildContext context) {
    final List<String> _parts = data.split(FileCabinet.BM_SEP);
    final String _title = _parts[0];
    final String _url = _parts[1];
    final Future<Translation> _eTitle = _title.translate();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.bookmark, size: 35),
        const SizedBox(width: 5),
        const _SideLine(),
        Flexible(
          child: ListTile(
            onTap: () => goToUrl(_url),
            title: Text(
              _title,
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FutureBuilder<Translation>(
                  future: _eTitle,
                  builder: (context, snapshot) {
                    return Text(
                      snapshot.data?.text ?? "N/A",
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      textScaleFactor: 1.5,
                    );
                  },
                ),
                const SizedBox(height: 3),
                WriteJapanese(
                  _url,
                  wrap: false,
                  overFlow: TextOverflow.fade,
                ),
              ],
            ),
          ),
        ),
        IconButton(
          icon: Icon(Icons.delete),
          onPressed: () => deleter(data),
          iconSize: 30,
          splashRadius: 25,
        ),
      ],
    );
  }
}

class _SideLine extends StatelessWidget {
  const _SideLine({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90,
      width: 1,
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(width: 2),
        ),
      ),
    );
  }
}

extension Bookmarker on List<String> {
  List<Bookmark> toBookmarks(
    void Function(String) _mover,
    void Function(String) _deleter,
  ) {
    return map((e) => Bookmark(e, goToUrl: _mover, deleter: _deleter)).toList();
  }
}
