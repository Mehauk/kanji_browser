// ignore_for_file: constant_identifier_names

import 'package:kanji_browser/utils/file_cabinet.dart';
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

  void reset() => prefs.clear();

  static void saveTabDetails(TabRecord tabDetails) {
    DataCabinet().lastID = tabDetails.id;
    DataCabinet().lastUrl = tabDetails.currentUrl;
    DataCabinet().lastHC = tabDetails.historyCount;
    DataCabinet().offset = tabDetails.offset;
  }

  static const String _TID = "tabId";
  int get lastID => prefs.getInt(_TID) ?? -1;
  set lastID(int id) => prefs.setInt(_TID, id);

  static const String _CURL = "lastUrl";
  String get lastUrl => prefs.getString(_CURL)!;
  set lastUrl(String urls) => prefs.setString(_CURL, urls);

  static const String _HC = "hictoryCount";
  int get lastHC => prefs.getInt(_HC)!;
  set lastHC(int n) => prefs.setInt(_HC, n);

  static const String _KRS = "offSet";
  double get offset => prefs.getDouble(_KRS)!;
  set offset(double offset) => prefs.setDouble(_KRS, offset);

  static const String _WORD = "lastWord";
  String? get lastWord => prefs.getString(_WORD);
  set lastWord(String? wordJson) {
    if (wordJson != null) prefs.setString(_WORD, wordJson);
    prefs.remove(_WORD);
  }
}
