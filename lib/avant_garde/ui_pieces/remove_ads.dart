import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class RemoveAds extends StatelessWidget {
  const RemoveAds({Key? key}) : super(key: key);

  Future _fetchOffers(c) async {
    try {
      final List<Package> _packages = (await Purchases.getOfferings())
          .getOffering("Pro")!
          .availablePackages;

      await Purchases.purchasePackage(_packages.first);
      KB.removeAds(c);
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: InkWell(
        onTap: () => _fetchOffers(context),
        child: Container(
          padding: EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.redAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.remove_circle, color: Colors.red),
              const SizedBox(width: 5),
              Titler("Remove Ads", scale: 0.8),
            ],
          ),
        ),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
