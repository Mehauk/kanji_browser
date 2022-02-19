import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/tools/Ad_State.dart';
import 'package:kanji_browser/pages/Home.dart';
import 'package:kanji_browser/theme/Theme.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  var prefs = SharedPreferences.getInstance();
  final initFuture = MobileAds.instance.initialize();
  final adState = AdState(initFuture);

  // // TEST ADS
  // RequestConfiguration config = RequestConfiguration(
  //   testDeviceIds: [S
  //     '6720D9D1285DBD5B56AA9947A58DEA98',
  //   ],
  // );
  // MobileAds.instance.updateRequestConfiguration(config);
  // // TEST ADS

  prefs.then((value) => runApp(Provider.value(
        value: adState,
        builder: (context, child) => MyApp(prefs: value),
      )));
}

class MyApp extends StatefulWidget {
  final prefs;
  const MyApp({Key? key, this.prefs}) : super(key: key);

  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool darkness = false;

  @override
  void initState() {
    super.initState();
    currentTheme.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    currentTheme.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    darkness = widget.prefs.getBool("darkness") ?? false;
    if (darkness) {
      currentTheme.toggleTheme();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeP(
        prefs: widget.prefs,
        darkness: darkness,
      ),
      theme: CustomTheme.lightTheme,
      darkTheme: CustomTheme.darkTheme,
      themeMode: currentTheme.currentTheme,
    );
  }
}
