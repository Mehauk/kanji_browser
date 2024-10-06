import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/repository/data_cabinet.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MobileAds.instance.initialize();
  initPlatformPurchases();

  appRunner();
}

Future<void> initPlatformPurchases() async {
  await Purchases.setDebugLogsEnabled(false);
  PurchasesConfiguration configuration =
      PurchasesConfiguration("goog_nbAFwNaOOGlfCusCkWbEGnQmXHo");
  await Purchases.configure(configuration);
}

void appRunner() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  DataCabinet cabinet = DataCabinet(prefs);
  runApp(KanjiBrowser(cabinet));
}
