import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdvertRepository {
  static String get interAdID => Platform.isAndroid
      ? 'ca-app-pub-4686373028658100/5163716940'
      : 'ca-app-pub-4686373028658100/4369510021';

  static String get bannerAdID => Platform.isAndroid
      ? 'ca-app-pub-4686373028658100/1117704303'
      : 'ca-app-pub-4686373028658100/9000349167';

  // // TEST ADS
  // static String get interAdID => Platform.isAndroid
  //     ? 'ca-app-pub-3940256099942544/1033173712'
  //     : 'ca-app-pub-3940256099942544/4411468910';

  // static String get bannerAdID => Platform.isAndroid
  //     ? 'ca-app-pub-3940256099942544/6300978111'
  //     : 'ca-app-pub-3940256099942544/2934735716';

  static final BannerAdListener bannerListner = BannerAdListener();
}
