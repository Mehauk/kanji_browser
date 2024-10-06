import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/config/palette.dart';
import 'package:kanji_browser/avant_garde/navigation/compass.dart';
import 'package:kanji_browser/avant_garde/repository/data_cabinet.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class KanjiBrowser extends StatefulWidget {
  final DataCabinet _cabinet;

  const KanjiBrowser(
    this._cabinet, {
    Key? key,
  }) : super(key: key);
  @override
  State<KanjiBrowser> createState() => KB(_cabinet);
}

class KB extends State<KanjiBrowser> {
  final DataCabinet cabinet;
  final Mecab _cab = Mecab();
  bool darkMode = true;
  bool enableAds = true;
  bool showExpBar = false;

  //Kanji Game
  late final Future<bool> hasLoadedBasicKanji;

  //InterAd
  InterstitialAd? _interAd;
  int _timeLastShown = 0;

  KB(this.cabinet);

  static KB of(BuildContext context) => context.findAncestorStateOfType<KB>()!;

  static DataCabinet getDataCabin(BuildContext context) => of(context).cabinet;
  static void levelUp(BuildContext context, bool kana,
      {double increase = 0.2}) {
    KB _kb = of(context);
    _kb.setState(() => _kb.showExpBar = true);
    _kb.cabinet.levelUpExp(kana, increase: increase);
  }

  static Mecab getMeCab(BuildContext context) => of(context)._cab;

  static removeAds(BuildContext context) {
    KB _kb = KB.of(context);
    _kb._checkPurchases();
  }

  void _initAd() {
    InterstitialAd.load(
        adUnitId: AdvertRepository.interAdID,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) {
            _interAd = ad;
            _interAd!.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad0) {
                _timeLastShown = DateTime.now().millisecondsSinceEpoch;
                _interAd?.dispose();
                _initAd();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                _interAd?.dispose();
              },
            );
          },
          onAdFailedToLoad: (_) => null,
        ));
  }

  void _checkPurchases() async {
    try {
      CustomerInfo purchaserInfo = await Purchases.getCustomerInfo();
      if (purchaserInfo.entitlements.all["Pro"]?.isActive ?? false) {
        setState(() {
          enableAds = false;
        });
      }
    } catch (e) {}
  }

  static void showInterAd(BuildContext context) {
    final KB _kb = KB.of(context);
    if (_kb.enableAds &&
        _kb._interAd != null &&
        DateTime.now().millisecondsSinceEpoch - _kb._timeLastShown >
            60000 * 5) // 60000 is a minute
      _kb._interAd!.show();
  }

  @override
  void initState() {
    _startCab();
    _initAd();
    _checkPurchases();
    hasLoadedBasicKanji = FileCabinet.buildVisitedTable();
    darkMode = cabinet.readDarkness();

    // disable ads override
    // this.enableAds = false;

    super.initState();
  }

  @override
  void dispose() {
    _cab.destroy();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: Palette.lightTheme,
      darkTheme: Palette.darkTheme,
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      home: Stack(
        children: [
          LightHouse(),
          if (showExpBar)
            _ExpIndicator((() => setState(() => showExpBar = false))),
        ],
      ),
    );
  }

  // for dark to light and back
  void toggleTheme() {
    setState(() {
      darkMode = !darkMode;
      cabinet.writeDarkness(darkMode);
    });
  }

  Future<void> _startCab() async {
    await _cab.init("assets/ipadic", true);
  }
}

class _ExpIndicator extends StatefulWidget {
  final void Function() onEnd;
  const _ExpIndicator(this.onEnd, {Key? key}) : super(key: key);

  @override
  State<_ExpIndicator> createState() => _ExpIndicatorState();
}

class _ExpIndicatorState extends State<_ExpIndicator> {
  double value = 100;
  double opacity = 1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      setState(() {
        value = 0;
        opacity = 0.6;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData themer = Theme.of(context);
    return SafeArea(
      child: Container(
        margin: EdgeInsets.only(top: 20),
        alignment: Alignment.topCenter,
        child: AnimatedOpacity(
          opacity: opacity,
          duration: Duration(milliseconds: 300),
          onEnd: widget.onEnd,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: themer.colorScheme.secondary,
                  borderRadius: BorderRadius.circular(8),
                ),
                width: 50,
                child: AnimatedContainer(
                  margin: EdgeInsets.only(right: value),
                  height: 8,
                  decoration: BoxDecoration(
                    color: themer.colorScheme.onSecondary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  duration: Duration(milliseconds: 300),
                ),
              ),
              SizedBox(width: 10),
              Material(
                color: themer.scaffoldBackgroundColor,
                child: Text(
                  "+XP",
                  style: themer.textTheme.headline2!.copyWith(
                      color: themer.colorScheme.onSecondary, fontSize: 16),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
