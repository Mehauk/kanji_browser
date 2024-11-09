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

  static const String _CURL = "lastUrl";
  String get lastUrl => prefs.getString(_CURL) ?? 'https://www.google.com';
  set lastUrl(String urls) => prefs.setString(_CURL, urls);

  static const String _KRS = "offSet";
  double get offset => prefs.getDouble(_KRS) ?? 0;
  set offset(double offset) => prefs.setDouble(_KRS, offset);
}
