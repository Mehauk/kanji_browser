import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:kanji_browser/tools/Ad_State.dart';

class AdvertRepository {
  final initFuture = MobileAds.instance.initialize();
  late AdState adState;

  AdvertRepository() {
    adState = AdState(initFuture);
  }
}
