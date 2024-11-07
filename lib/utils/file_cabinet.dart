// ignore_for_file: constant_identifier_names

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:kanji_browser/models/sounds.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

abstract class FileCabinet {
  static const String KANA_JSON_PATH = "assets/data/kana.json";
  static const String KANJI_JSON_PATH = "assets/data/kanji.json";
  static const String WORDS_DB_PATH = "assets/data/words.sqlite3";
  static const String SOUNDS_TABLE = "Sounds";
  static const String VISITED_TABLE = "Visited";

  static const int TOTAL_SOUNDS = 215;

  static Database? db_;

  static Future<Database> _getDB() async {
    if (db_ != null) return db_!;

    Directory applicationDirectory = await getApplicationDocumentsDirectory();

    String dbPath = path.join(applicationDirectory.path, "WordsKanjis.db");

    bool dbExistsEnglish = await File(dbPath).exists();

    if (!dbExistsEnglish) {
      // Copy from asset
      ByteData data = await rootBundle.load(WORDS_DB_PATH);
      List<int> bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

      // Write and flush the bytes written
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }
    db_ = await openDatabase(dbPath);
    await buildVisitedTable();
    return db_!;
  }

  static closeDB() {
    db_?.close();
    db_ = null;
  }

  // _________________________WORDS_________________________
  static Future<Map<String, Object?>?> getEntry(String word) async {
    final Database db = await _getDB();

    try {
      final List<Map<String, Object?>> lister = await db.query(
        "Words",
        where: "word = ? OR kana = ?",
        whereArgs: [word, word],
        orderBy: "freq DESC",
      );

      return lister.first;
    } catch (e) {
      // BAD STATE (IDK) happens with chiisai-tsu
      return null;
    }
  }

  static Future<List<Map<String, Object?>>> getKanjiSounds(String word) async {
    List<Map<String, Object?>> kjs = [];

    final Database db = await _getDB();

    for (var i = 0; i < word.length; i++) {
      List<Map<String, Object?>> res = await db.query(
        "kanji",
        where: "letter = ?",
        whereArgs: [word[i]],
      );

      if (res.isNotEmpty) kjs.add(res.first);
    }

    return kjs;
  }

  // _________________________VISIT_________________________
  static Future<List> getBaseKanji() async {
    return jsonDecode(await rootBundle.loadString(KANJI_JSON_PATH));
  }

  static Future<bool> buildVisitedTable() async {
    Database db = await _getDB();

    final bool soundsTableExists = (await db.rawQuery(
          "SELECT Count(*) FROM sqlite_master WHERE type='table' AND name='$VISITED_TABLE'",
        ))[0]["Count(*)"] ==
        1;

    if (!soundsTableExists) {
      await db.execute("DROP TABLE IF EXISTS $VISITED_TABLE");
      await db.execute("CREATE TABLE $VISITED_TABLE (visitedword TEXT PRIMARY KEY, visits INT)");
    }

    return true;
  }

  static Future<void> visitEntry(String word, {int visitAdder = 2}) async {
    final Database db = await _getDB();

    int visits = visitAdder;
    final List l = (await db.query(VISITED_TABLE, where: "visitedword = ?", whereArgs: [word]));
    if (l.isNotEmpty) visits = visits + l.first["visits"] as int;

    if (visits > 7) visits = 7;
    if (visits < 1) visits = 1;

    await db.insert(
      VISITED_TABLE,
      {"visitedword": word, "visits": visits},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<int> getNumberVisited() async {
    final Database db = await _getDB();
    return (await db.query(VISITED_TABLE, columns: ["COUNT(*)"]))[0]["COUNT(*)"] as int;
  }

  static Future<List<KanjiModel>> getVisitedWords({required int n}) async {
    final Database db = await _getDB();

    final List<Map<String, Object?>> lm = await db.query(
      "$VISITED_TABLE, Words",
      where: "visitedword = word",
      orderBy: "RANDOM() * (1 + freq) * visits DESC",
      limit: n,
    );

    final int n1 = lm.length;
    if (n1 < 2) return [];

    List<KanjiModel> lk = [];
    for (var i = 0; i < n1; i++) {
      int x = i;
      int ind = i;
      while ((ind - x).abs() < 1) {
        x = Random().nextInt(n1);
      }
      lk.add(KanjiModel(
        lm[i],
        fakeMean: lm[x]["mean"] as String,
      ));
    }

    return lk;
  }

  // _________________________SITES_________________________
  static const BM_SEP = "||092|";

  static Future<File> get _localBookmarkFile async {
    final String path = (await getApplicationDocumentsDirectory()).path;
    return File('$path/db.txt');
  }

  static Future<List<String>> readBookmarks() async {
    try {
      final File file = await _localBookmarkFile;
      final String body = await file.readAsString(); // nothing to read causes exception
      return body.split("\n").where((element) => element != "").toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> writeBookmarks(List<String> marks) async {
    (await _localBookmarkFile).writeAsString(marks.join("\n"));
  }

  static Future<bool> checkBookmark(String title, String url) async {
    final List<String> ls = await readBookmarks();
    for (String _l in ls) {
      if (_l.isNotEmpty) {
        List<String> parts = _l.split(BM_SEP);
        if (url == parts[1]) return true;
      }
    }
    return false;
  }

  static Future<void> togglBookmark(String title, String url) async {
    List<String> ls = await readBookmarks();
    final bool marked = await checkBookmark(title, url);
    final String saver = "$title$BM_SEP$url";
    if (!marked) {
      ls.insert(0, saver);
    } else {
      ls.remove(saver);
    }

    await writeBookmarks(ls);
  }

  static Future<bool> updateBookmark(String title, String url) async {
    List<String> ls = (await readBookmarks());

    for (var i = 0; i < ls.length; i++) {
      if (ls[i].split(BM_SEP)[0].difference(title) < 2 && ls[i].split(BM_SEP)[1].difference(url) < 3) {
        ls[i] = "$title$BM_SEP$url";
        await writeBookmarks(ls);
        return true;
      }
    }

    return false;
  }

  static void clearBookmarks() async {
    (await _localBookmarkFile).delete();
  }
}

extension Diff on String {
  int difference(String other) {
    final int len = length;
    final int oLen = other.length;

    int i = 0;
    int diffs = 0;
    while (i < min(len, oLen)) {
      diffs += (this[i] == other[i]) ? 0 : 1;
      i += 1;
    }

    return (len - oLen).abs() + diffs;
  }
}
