import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/repository/advert_repo.dart';
import 'package:kanji_browser/avant_garde/repository/file_cabinet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  appRunner();
}

void appRunner() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  FileCabinet cabinet = FileCabinet(prefs);
  AdvertRepository advertRepository = AdvertRepository();

  runApp(KanjiBrowser(advertRepository, cabinet));
}
