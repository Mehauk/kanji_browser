// ignore_for_file: constant_identifier_names

import 'package:shared_preferences/shared_preferences.dart';

class DataCabinet {
  static DataCabinet? _instance;
  late final SharedPreferences prefs;
  Future<void> init() async => prefs = await SharedPreferences.getInstance();

  DataCabinet._();

  factory DataCabinet() {
    _instance ??= DataCabinet._();
    return _instance!;
  }

  static const String CURL = "lastUrl";
  String get lastUrl => prefs.getString(CURL) ?? 'https://ncode.syosetu.com/n0250js/1/';
  set lastUrl(String urls) => prefs.setString(CURL, urls);

  static const String KRS = "offSet";
  double get offset => prefs.getDouble(KRS) ?? 0;
  set offset(double offset) => prefs.setDouble(KRS, offset);
}
