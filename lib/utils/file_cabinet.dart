// ignore_for_file: constant_identifier_names

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:kanji_browser/models/sounds.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

class FileCabinet {
  final String KANA_JSON_PATH = "assets/data/kana.json";
  final String KANJI_JSON_PATH = "assets/data/kanji.json";
  final String WORDS_DB_PATH = "assets/data/words.sqlite3";
  final String SOUNDS_TABLE = "Sounds";
  final String VISITED_TABLE = "Visited";

  late final String dbPath;

  // _________________________KA NA_________________________
  Future<List> getKana() async {
    return jsonDecode(await rootBundle.loadString(KANA_JSON_PATH));
  }

  Future<bool> buildKanaDB({bool rebuild = false}) async {
    String basePath = await getDatabasesPath();
    String dbPath = path.join(basePath, "$SOUNDS_TABLE.sqlite3");
    Database db = await openDatabase(dbPath);

    bool soundsTableExists = (await db.rawQuery(
          "SELECT Count(*) FROM sqlite_master WHERE type='table' AND name='$SOUNDS_TABLE'",
        ))[0]["Count(*)"] ==
        1;

    if (!soundsTableExists || rebuild) {
      await db.execute("DROP TABLE IF EXISTS $SOUNDS_TABLE");
      await db.execute(
          "CREATE TABLE $SOUNDS_TABLE (ord INT PRIMARY KEY, kata TEXT NOT NULL, hira TEXT NOT NULL, sound TEXT NOT NULL, hard INT NOT NULL, complexity int NOT NULL)");

      List kana = await getKana();

      int order = 0;

      for (var _l in kana) {
        for (var _d in _l) {
          await db.insert(SOUNDS_TABLE, {
            "ord": order,
            "kata": _d["kana"],
            "hira": _d["hira"],
            "sound": _d["eng"],
            "hard": 1,
            "complexity": (_d["hira"] as String).length
          });

          order += 1;
        }
      }
    }

    return true;
  }

  Future<Database> getSoundsDB() async {
    String basePath = await getDatabasesPath();
    String dbPath = path.join(basePath, "$SOUNDS_TABLE.sqlite3");

    Database db = await openDatabase(dbPath);

    return db;
  }

  Future<int> getMaxSounds() async {
    final Database db = await getSoundsDB();
    return (await db.query(SOUNDS_TABLE, columns: ["COUNT(*)"]))[0]["COUNT(*)"]
        as int;
  }

  Future<List<KanaModel>> getSoundsToTeach({
    required int lastTaught,
    int n = 5,
  }) async {
    final Database db = await getSoundsDB();

    List<Map<String, Object?>> res = await db.query(
      SOUNDS_TABLE,
      where: "ord >= ? AND ord < ?",
      whereArgs: [lastTaught, lastTaught + n],
    );

    List<KanaModel> kanas = [];

    for (var _e in res) {
      kanas.add(KanaModel(_e));
    }

    return kanas;
  }

  // Future<List<KanaModel>> getSoundsToPractice({
  //   required int lastTaught,
  //   int n = 5,
  // }) async {
  //   final Database db = await getSoundsDB();

  //   List<Map<String, Object?>> res = await db.query(
  //     SOUNDS_TABLE,
  //     where: (lastTaught >= 0 && lastTaught < DataCabinet.TOTAL_SOUNDS)
  //         ? "ord <= ?"
  //         : null, // 71 is tsu (max + 71 for kata)
  //     whereArgs: (lastTaught >= 0 && lastTaught < DataCabinet.TOTAL_SOUNDS)
  //         ? [lastTaught - 1]
  //         : null,
  //     orderBy: "RANDOM() * hard",
  //     limit: n,
  //   );

  //   List<KanaModel> kanas = [];

  //   for (var _e in res) {
  //     kanas.add(KanaModel(_e));
  //   }

  //   return kanas;
  // }

  Future<void> updateDifficulty(bool correct, KanaModel model) async {
    Database db = await getSoundsDB();

    int setHard = model.difficulty;
    setHard += correct ? -1 : 1;
    if (setHard > 3) setHard = 3;
    if (setHard < 1) setHard = 1;

    if (!correct) {
      print(setHard.toString() + model.sound!);
    }

    db.update(
      SOUNDS_TABLE,
      {"hard": setHard},
      where: "ord = ?",
      whereArgs: [model.ord],
    );
  }

  Future<List<KanaModel>> getExtraKanaModels({
    Future<KanaModel>? current,
    int limit = 2,
  }) async {
    final Database db = await getSoundsDB();
    final KanaModel? cK = await current;
    List<Map<String, Object?>> res = await db.query(
      SOUNDS_TABLE,
      orderBy: "RANDOM()",
      where:
          "NOT sound == ? AND NOT sound == ? AND complexity == ? AND ord >= ?",
      whereArgs: [
        cK?.sound ?? "n",
        "**",
        cK?.hiragana!.length ?? 1,
        (cK == null) ? 5 : 0
      ],
      limit: limit,
    );

    List<KanaModel> kanas = [];

    for (var _e in res) {
      kanas.add(KanaModel(_e));
    }

    if (cK != null) kanas.add(cK);

    return kanas;
  }

  Future<KanaModel> getTsuModel({
    bool changeOrd = false,
  }) async {
    final List<KanaModel> res = await getExtraKanaModels();

    final KanaModel ck = await _getTsu();
    final int index = 1 + Random().nextInt(res.length - 1);

    res.insert(index, ck);

    final KanaModel result = res.reduce((a, b) => a + b);

    return result.copywith(
      result.hiragana,
      result.katakana,
      result.sound,
      ord: ck.ord + (changeOrd ? 1 : 0),
    );
  }

  Future<KanaModel> _getTsu() async {
    final Database db = await getSoundsDB();
    List<Map<String, Object?>> res = await db.query(
      SOUNDS_TABLE,
      where: "sound == ?",
      whereArgs: ["**"],
    );

    return KanaModel(res[0]);
  }

  // _________________________WORDS_________________________
  Future<void> saveWordsDB() async {
    Directory applicationDirectory = await getApplicationDocumentsDirectory();

    dbPath = path.join(applicationDirectory.path, "WordsKanjis.db");

    bool dbExistsEnglish = await File(dbPath).exists();

    if (!dbExistsEnglish) {
      // Copy from asset
      ByteData data = await rootBundle.load(WORDS_DB_PATH);
      List<int> bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

      // Write and flush the bytes written
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }
  }

  Future<Database> getWordsDB() async {
    Directory applicationDirectory = await getApplicationDocumentsDirectory();

    String dbPath = path.join(applicationDirectory.path, "WordsKanjis.db");

    bool dbExistsEnglish = await File(dbPath).exists();

    if (!dbExistsEnglish) {
      // Copy from asset
      ByteData data = await rootBundle.load(WORDS_DB_PATH);
      List<int> bytes =
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);

      // Write and flush the bytes written
      await File(dbPath).writeAsBytes(bytes, flush: true);
    }
    return await openDatabase(dbPath);
  }

  Future<Map<String, Object?>?> getEntry(String word) async {
    final Database db = await getWordsDB();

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

  Future<List<Map<String, Object?>>> getKanjiSounds(String word) async {
    List<Map<String, Object?>> kjs = [];

    final Database db = await getWordsDB();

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
  Future<List> getBaseKanji() async {
    return jsonDecode(await rootBundle.loadString(KANJI_JSON_PATH));
  }

  Future<bool> buildVisitedTable() async {
    Database db = await getWordsDB();

    final bool soundsTableExists = (await db.rawQuery(
          "SELECT Count(*) FROM sqlite_master WHERE type='table' AND name='$VISITED_TABLE'",
        ))[0]["Count(*)"] ==
        1;

    if (!soundsTableExists) {
      await db.execute("DROP TABLE IF EXISTS $VISITED_TABLE");
      await db.execute(
          "CREATE TABLE $VISITED_TABLE (visitedword TEXT PRIMARY KEY, visits INT)");

      // List _kana = await getBaseKanji();

      // for (var _l in _kana) {
      //   await _db.insert(
      //     WORDS_TABLE,
      //     {"kanji": _l},
      //     conflictAlgorithm: ConflictAlgorithm.ignore,
      //   );
      // }
    }

    return true;
  }

  Future<void> visitEntry(String word, {int visitAdder = 2}) async {
    final Database db = await getWordsDB();

    int visits = visitAdder;
    final List l = (await db
        .query(VISITED_TABLE, where: "visitedword = ?", whereArgs: [word]));
    if (l.isNotEmpty) visits = visits + l.first["visits"] as int;

    if (visits > 7) visits = 7;
    if (visits < 1) visits = 1;

    await db.insert(
      VISITED_TABLE,
      {"visitedword": word, "visits": visits},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> getNumberVisited() async {
    final Database db = await getWordsDB();
    return (await db.query(VISITED_TABLE, columns: ["COUNT(*)"]))[0]["COUNT(*)"]
        as int;
  }

  Future<List<KanjiModel>> getVisitedWords({required int n}) async {
    final Database db = await getWordsDB();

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
  final BM_SEP = "||092|";

  Future<File> get _localBookmarkFile async {
    final String path = (await getApplicationDocumentsDirectory()).path;
    return File('$path/db.txt');
  }

  Future<List<String>> readBookmarks() async {
    try {
      final File file = await _localBookmarkFile;
      final String body =
          await file.readAsString(); // nothing to read causes exception
      return body.split("\n").where((element) => element != "").toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> writeBookmarks(List<String> marks) async {
    (await _localBookmarkFile).writeAsString(marks.join("\n"));
  }

  Future<bool> checkBookmark(String title, String url) async {
    final List<String> ls = await readBookmarks();
    for (String _l in ls) {
      if (_l.isNotEmpty) {
        List<String> parts = _l.split(BM_SEP);
        if (url == parts[1]) return true;
      }
    }
    return false;
  }

  Future<void> togglBookmark(String title, String url) async {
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

  Future<bool> updateBookmark(String title, String url) async {
    List<String> ls = (await readBookmarks());

    for (var i = 0; i < ls.length; i++) {
      if (ls[i].split(BM_SEP)[0].difference(title) < 2 &&
          ls[i].split(BM_SEP)[1].difference(url) < 3) {
        ls[i] = "$title$BM_SEP$url";
        await writeBookmarks(ls);
        return true;
      }
    }

    return false;
  }

  void clearBookmarks() async {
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
