import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdState {
  Future<InitializationStatus> initialization;

  InterstitialAd? _ad;

  AdState(this.initialization);

  String get adID => Platform.isAndroid
      ? 'ca-app-pub-4686373028658100/5163716940'
      : 'ca-app-pub-4686373028658100/4369510021';

  String get bannerID => Platform.isAndroid
      ? 'ca-app-pub-4686373028658100/1117704303'
      : 'ca-app-pub-4686373028658100/9000349167';

  // // TEST ADS
  // String get AdID => Platform.isAndroid
  //     ? 'ca-app-pub-3940256099942544/1033173712'
  //     : 'ca-app-pub-3940256099942544/4411468910';

  // String get BannerID => Platform.isAndroid
  //     ? 'ca-app-pub-3940256099942544/6300978111'
  //     : 'ca-app-pub-3940256099942544/2934735716';
  // // TEST ADS

  AdListener get adListener => AdListener(
        onAdClosed: (ad) {
          _ad?.dispose();
        },
        onAdFailedToLoad: (ad, error) {
          _ad?.dispose();
        },
      );

  void setAd(InterstitialAd ad) {
    _ad = ad;
  }
}
