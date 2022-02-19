import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

@immutable
class FileCabinet {
  final Future<SharedPreferences> prefs = SharedPreferences.getInstance();

  Future<String?> readBookmarks() async {
    return "LOL";
  }

  Future<String?> writeBookmarks() async {
    return "LOL";
  }
}
