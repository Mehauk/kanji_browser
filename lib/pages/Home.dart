import 'package:flutter/material.dart';
import 'package:kanji_browser/pieces/About.dart';
import 'package:kanji_browser/navigation/Navigator.dart';
import 'package:kanji_browser/pieces/BottomBar.dart';
import 'package:kanji_browser/navigation/Landing.dart';
import 'package:kanji_browser/pieces/MyDrawer.dart';
import 'package:kanji_browser/pieces/Search.dart';
import 'package:kanji_browser/theme/Texting.dart';
import 'package:kanji_browser/theme/Theme.dart';
import 'package:mecab_dart/mecab_dart.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeP extends StatefulWidget {
  final prefs;
  final darkness;
  HomeP({Key? key, this.prefs, required this.darkness}) : super(key: key);

  @override
  HomePState createState() => HomePState(
        prefs: prefs,
        isDark: darkness,
      );
}

class HomePState extends State<HomeP> {
  bool isDark;
  SharedPreferences? prefs;

  HomePState({Key? key, this.prefs, required this.isDark});

  static double scrollOld = 0;
  static bool doOverride = false;
  static double? offsetOverride;
  bool isSearch = false;
  bool isReading = false;
  bool isAbout = false;
  bool firstTime = false;
  double pageIdex = Compass.ship;
  int startItems = 0;
  String title = '';
  String url = "";
  String currentBookmark = '';
  Function? useSearch;
  List dim3d = [];
  SearchNote didSearch1 = SearchNote();
  GoBackward gB = GoBackward();
  GoRefresh gR = GoRefresh();
  GoForward gF = GoForward();
  GoBookmark gBK = GoBookmark();
  Mecab tagger = Mecab();
  List<String> bigBoi = [
    'ぁ',
    'あ',
    'ぃ',
    'い',
    'ぅ',
    'う',
    'ぇ',
    'え',
    'ぉ',
    'お',
    'か',
    'が',
    'き',
    'ぎ',
    'く',
    'ぐ',
    'け',
    'げ',
    'こ',
    'ご',
    'さ',
    'ざ',
    'し',
    'じ',
    'す',
    'ず',
    'せ',
    'ぜ',
    'そ',
    'ぞ',
    'た',
    'だ',
    'ち',
    'ぢ',
    'っ',
    'つ',
    'づ',
    'て',
    'で',
    'と',
    'ど',
    'な',
    'に',
    'ぬ',
    'ね',
    'の',
    'は',
    'ば',
    'ぱ',
    'ひ',
    'び',
    'ぴ',
    'ふ',
    'ぶ',
    'ぷ',
    'へ',
    'べ',
    'ぺ',
    'ほ',
    'ぼ',
    'ぽ',
    'ま',
    'み',
    'む',
    'め',
    'も',
    'ゃ',
    'や',
    'ゅ',
    'ゆ',
    'ょ',
    'よ',
    'ら',
    'り',
    'る',
    'れ',
    'ろ',
    'ゎ',
    'わ',
    'ゐ',
    'ゑ',
    'を',
    'ん',
    'ゔ',
    'ゞ',
    '゛',
    '゜',
    'ー',
    'ｰ',
    'ァ',
    'ア',
    'ィ',
    'イ',
    'ゥ',
    'ウ',
    'ェ',
    'エ',
    'ォ',
    'オ',
    'カ',
    'ガ',
    'キ',
    'ギ',
    'ク',
    'グ',
    'ケ',
    'ゲ',
    'コ',
    'ゴ',
    'サ',
    'ザ',
    'シ',
    'ジ',
    'ス',
    'ズ',
    'セ',
    'ゼ',
    'ソ',
    'ゾ',
    'タ',
    'ダ',
    'チ',
    'ヂ',
    'ッ',
    'ツ',
    'ヅ',
    'テ',
    'デ',
    'ト',
    'ド',
    'ナ',
    'ニ',
    'ヌ',
    'ネ',
    'ノ',
    'ハ',
    'バ',
    'パ',
    'ヒ',
    'ビ',
    'ピ',
    'フ',
    'ブ',
    'プ',
    'ヘ',
    'ベ',
    'ペ',
    'ホ',
    'ボ',
    'ポ',
    'マ',
    'ミ',
    'ム',
    'メ',
    'モ',
    'ャ',
    'ヤ',
    'ュ',
    'ユ',
    'ョ',
    'ヨ',
    'ラ',
    'リ',
    'ル',
    'レ',
    'ロ',
    'ヮ',
    'ワ',
    'ヰ',
    'ヱ',
    'ヲ',
    'ン',
    'ヴ',
    'ヵ',
    'ヶ',
    'ヷ',
    'ヸ',
    'ヹ',
    'ヺ',
    '・',
    '゛',
    '゜',
    'ー',
    'ヽ',
    'ヾ',
    'ㇰ',
    'ㇱ',
    'ㇲ',
    'ㇳ',
    'ㇴ',
    'ㇵ',
    'ㇶ',
    'ㇷ',
    'ㇸ',
    'ㇹ',
    'ㇺ',
    'ㇻ',
    'ㇼ',
    'ㇽ',
    'ㇾ',
    'ㇿ',
    '㋐',
    '㋑',
    '㋒',
    '㋓',
    '㋔',
    '㋕',
    '㋖',
    '㋗',
    '㋘',
    '㋙',
    '㋚',
    '㋛',
    '㋜',
    '㋝',
    '㋞',
    '㋟',
    '㋠',
    '㋡',
    '㋢',
    '㋣',
    '㋤',
    '㋥',
    '㋦',
    '㋧',
    '㋨',
    '㋩',
    '㋪',
    '㋫',
    '㋬',
    '㋭',
    '㋮',
    '㋯',
    '㋰',
    '㋱',
    '㋲',
    '㋳',
    '㋴',
    '㋵',
    '㋶',
    '㋷',
    '㋸',
    '㋹',
    '㋺',
    '㋻',
    '㋼',
    '㋽',
    '㋾',
    '･',
    'ｦ',
    'ｧ',
    'ｨ',
    'ｩ',
    'ｪ',
    'ｫ',
    'ｬ',
    'ｭ',
    'ｮ',
    'ｯ',
    'ｰ',
    'ｱ',
    'ｲ',
    'ｳ',
    'ｴ',
    'ｵ',
    'ｶ',
    'ｷ',
    'ｸ',
    'ｹ',
    'ｺ',
    'ｻ',
    'ｼ',
    'ｽ',
    'ｾ',
    'ｿ',
    'ﾀ',
    'ﾁ',
    'ﾂ',
    'ﾃ',
    'ﾄ',
    'ﾅ',
    'ﾆ',
    'ﾇ',
    'ﾈ',
    'ﾉ',
    'ﾊ',
    'ﾋ',
    'ﾌ',
    'ﾍ',
    'ﾎ',
    'ﾏ',
    'ﾐ',
    'ﾑ',
    'ﾒ',
    'ﾓ',
    'ﾔ',
    'ﾕ',
    'ﾖ',
    'ﾗ',
    'ﾘ',
    'ﾙ',
    'ﾚ',
    'ﾛ',
    'ﾜ',
    'ﾝ',
    'ﾞ',
    'ﾟ'
  ];

  static HomePState? of(BuildContext context) =>
      context.findAncestorStateOfType<HomePState>();

  void startCab() async {
    await tagger.init("assets/ipadic", true);
  }

  void toggleAbout() {
    setState(() {
      isAbout = !isAbout;
    });
  }

  void toggleSearching() {
    setState(() {
      isSearch = !isSearch;
    });
  }

  void toggleTheme() {
    isDark = !isDark;
    currentTheme.toggleTheme();
    prefs?.setBool("darkness", isDark);
  }

  void toggleBookmark() {
    setState(() {
      pageIdex = 3;
    });
  }

  @override
  void initState() {
    super.initState();
    scrollOld = prefs?.getDouble('offSet') ?? 0.0;
    firstTime = prefs?.getBool('ftUSER') ?? true;
    // if (firstTime) {
    //   prefs?.setBool('ftUSER', false);
    // } else {
    //   // pageIdex = 3;
    // }
    startCab();
    url = prefs?.getString("lastUrl") ?? "https://google.com";
    navigator.addListener(() {
      setState(() {
        if (pageIdex == 1) {
          useSearch = null;
          title = "Bookmarks";
        } else if (pageIdex == 2) {
          useSearch = null;
          title = '';
        } else {
          title = url;
          useSearch = toggleSearching;
        }
      });
    });
  }

  @override
  void dispose() {
    navigator.dispose();
    tagger.destroy();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            centerTitle: true,
            title: Heading(title, onTap: useSearch),
            actions: [
              if (pageIdex != 3)
                IconButton(onPressed: toggleTheme, icon: Icon(Icons.wb_sunny)),
              if (pageIdex == 3)
                Row(
                  children: [
                    IconButton(
                      onPressed: () => gB.urlUpdate(),
                      icon: Icon(Icons.arrow_back_ios),
                      padding: EdgeInsets.zero,
                    ),
                    IconButton(
                      onPressed: () => gR.urlUpdate(),
                      icon: Icon(Icons.refresh),
                      padding: EdgeInsets.zero,
                    ),
                    IconButton(
                      onPressed: () => gF.urlUpdate(),
                      padding: EdgeInsets.zero,
                      icon: Icon(Icons.arrow_forward_ios),
                    ),
                  ],
                ),
            ],
          ),
          drawer: Drawer(
            child: MyDrawer(
              about: (_) {
                toggleAbout();
              },
            ),
          ),
          body: LandingPage(
            pageIdex: pageIdex,
            url: url,
          ),
        ),
        BarBottom(
          fullIdex: (value) {
            pageIdex = value;
          },
          idex0: pageIdex,
        ),
        if (isSearch)
          BigSearch(
            origin: url,
            concocter: (value) {
              setState(() {
                if (url != value) {
                  url = value;
                  didSearch1.urlUpdate();
                }
                title = url;
                isSearch = !isSearch;
              });
            },
          ),
        if (isAbout) AboutPage(toggleAbout),
      ],
    );
  }
}

class SearchNote with ChangeNotifier {
  static bool change = false;

  void urlUpdate() {
    change = !change;
    notifyListeners();
  }
}

class GoForward with ChangeNotifier {
  static bool change = false;

  void urlUpdate() {
    change = !change;
    notifyListeners();
  }
}

class GoRefresh with ChangeNotifier {
  static bool change = false;

  void urlUpdate() {
    change = !change;
    notifyListeners();
  }
}

class GoBackward with ChangeNotifier {
  static bool change = false;

  void urlUpdate() {
    change = !change;
    notifyListeners();
  }
}

class GoBookmark with ChangeNotifier {
  static bool change = false;

  void urlUpdate() {
    change = !change;
    notifyListeners();
  }
}
