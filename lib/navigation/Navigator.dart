import 'package:flutter/cupertino.dart';

Compass navigator = Compass();

class Compass with ChangeNotifier {
  static double ship = 2;

  void lightHouse(double island) {
    ship = island;
    notifyListeners();
  }
}
