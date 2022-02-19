import 'dart:io';

import 'package:path_provider/path_provider.dart';

Storage fileCabinet = Storage();

class Storage {
  Future<String> get localPath async {
    final dir = await getApplicationDocumentsDirectory();
    return dir.path;
  }

  Future<File> get localBookmarkFile async {
    final path = await localPath;
    return File('$path/db.txt');
  }

  Future<File> get localTabFile async {
    final path = await localPath;
    return File('$path/db2.txt');
  }

  Future<String?> readBookmarks() async {
    try {
      final file = await localBookmarkFile;
      String body = await file.readAsString();
      return body;
    } catch (e) {
      return null;
    }
  }

  Future<File> writeBookmarks(String data) async {
    final file = await localBookmarkFile;
    return file.writeAsString("$data");
  }

  Future<String?> readTabs() async {
    try {
      final file = await localTabFile;
      String body = await file.readAsString();
      return body;
    } catch (e) {
      return null;
    }
  }

  Future<File> writeTabs(String data) async {
    final file = await localTabFile;
    return file.writeAsString("$data");
  }
}
