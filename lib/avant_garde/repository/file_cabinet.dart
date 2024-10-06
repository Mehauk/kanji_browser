import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:kanji_browser/avant_garde/model/sounds.dart';
import 'package:kanji_browser/avant_garde/repository/data_cabinet.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

class FileCabinet {
  static const String KANA_JSON_PATH = "assets/data/kana.json";
  static const String KANJI_JSON_PATH = "assets/data/kanji.json";
  static const String WORDS_DB_PATH = "assets/data/words.sqlite3";
  static const String SOUNDS_TABLE = "Sounds";
  static const String VISITED_TABLE = "Visited";

  // _________________________KA NA_________________________
  static Future<List> getKana() async {
    return jsonDecode(await rootBundle.loadString(KANA_JSON_PATH));
  }

  static Future<bool> buildKanaDB({bool rebuild = false}) async {
    String _basePath = await getDatabasesPath();
    String _dbPath = path.join(_basePath, SOUNDS_TABLE + ".sqlite3");
    Database _db = await openDatabase(_dbPath);

    bool _soundsTableExists = (await _db.rawQuery(
          "SELECT Count(*) FROM sqlite_master WHERE type='table' AND name='$SOUNDS_TABLE'",
        ))[0]["Count(*)"] ==
        1;

    if (!_soundsTableExists || rebuild) {
      await _db.execute("DROP TABLE IF EXISTS $SOUNDS_TABLE");
      await _db.execute(
          "CREATE TABLE $SOUNDS_TABLE (ord INT PRIMARY KEY, kata TEXT NOT NULL, hira TEXT NOT NULL, sound TEXT NOT NULL, hard INT NOT NULL, complexity int NOT NULL)");

      List _kana = await getKana();

      int _order = 0;

      for (var _l in _kana) {
        for (var _d in _l) {
          await _db.insert(SOUNDS_TABLE, {
            "ord": _order,
            "kata": _d["kana"],
            "hira": _d["hira"],
            "sound": _d["eng"],
            "hard": 1,
            "complexity": (_d["hira"] as String).length
          });

          _order += 1;
        }
      }
    }

    return true;
  }

  static Future<Database> getSoundsDB() async {
    String _basePath = await getDatabasesPath();
    String _dbPath = path.join(_basePath, SOUNDS_TABLE + ".sqlite3");

    Database _db = await openDatabase(_dbPath);

    return _db;
  }

  static Future<int> getMaxSounds() async {
    final Database _db = await getSoundsDB();
    return (await _db.query(SOUNDS_TABLE, columns: ["COUNT(*)"]))[0]["COUNT(*)"]
        as int;
  }

  static Future<List<KanaModel>> getSoundsToTeach({
    required int lastTaught,
    int n = 5,
  }) async {
    final Database db = await getSoundsDB();

    List<Map<String, Object?>> _res = await db.query(
      SOUNDS_TABLE,
      where: "ord >= ? AND ord < ?",
      whereArgs: [lastTaught, lastTaught + n],
    );

    List<KanaModel> _kanas = [];

    for (var _e in _res) {
      _kanas.add(KanaModel(_e));
    }

    return _kanas;
  }

  static Future<List<KanaModel>> getSoundsToPractice({
    required int lastTaught,
    int n = 5,
  }) async {
    final Database db = await getSoundsDB();

    List<Map<String, Object?>> _res = await db.query(
      SOUNDS_TABLE,
      where: (lastTaught >= 0 && lastTaught < DataCabinet.TOTAL_SOUNDS)
          ? "ord <= ?"
          : null, // 71 is tsu (max + 71 for kata)
      whereArgs: (lastTaught >= 0 && lastTaught < DataCabinet.TOTAL_SOUNDS)
          ? [lastTaught - 1]
          : null,
      orderBy: "RANDOM() * hard",
      limit: n,
    );

    List<KanaModel> _kanas = [];

    for (var _e in _res) {
      _kanas.add(KanaModel(_e));
    }

    return _kanas;
  }

  static Future<void> updateDifficulty(bool correct, KanaModel model) async {
    Database _db = await getSoundsDB();

    int _setHard = model.difficulty;
    _setHard += correct ? -1 : 1;
    if (_setHard > 3) _setHard = 3;
    if (_setHard < 1) _setHard = 1;

    if (!correct) {
      print(_setHard.toString() + model.sound!);
    }

    _db.update(
      SOUNDS_TABLE,
      {"hard": _setHard},
      where: "ord = ?",
      whereArgs: [model.ord],
    );
  }

  static Future<List<KanaModel>> getExtraKanaModels({
    Future<KanaModel>? current,
    int limit = 2,
  }) async {
    final Database _db = await getSoundsDB();
    final KanaModel? _cK = await current;
    List<Map<String, Object?>> _res = await _db.query(
      SOUNDS_TABLE,
      orderBy: "RANDOM()",
      where:
          "NOT sound == ? AND NOT sound == ? AND complexity == ? AND ord >= ?",
      whereArgs: [
        _cK?.sound ?? "n",
        "**",
        _cK?.hiragana!.length ?? 1,
        (_cK == null) ? 5 : 0
      ],
      limit: limit,
    );

    List<KanaModel> _kanas = [];

    for (var _e in _res) {
      _kanas.add(KanaModel(_e));
    }

    if (_cK != null) _kanas.add(_cK);

    return _kanas;
  }

  static Future<KanaModel> getTsuModel({
    bool changeOrd = false,
  }) async {
    final List<KanaModel> _res = await getExtraKanaModels();

    final KanaModel _ck = await _getTsu();
    final int _index = 1 + Random().nextInt(_res.length - 1);

    _res.insert(_index, _ck);

    final KanaModel _result = _res.reduce((a, b) => a + b);

    return _result.copywith(
      _result.hiragana,
      _result.katakana,
      _result.sound,
      ord: _ck.ord + (changeOrd ? 1 : 0),
    );
  }

  static Future<KanaModel> _getTsu() async {
    final Database _db = await getSoundsDB();
    List<Map<String, Object?>> _res = await _db.query(
      SOUNDS_TABLE,
      where: "sound == ?",
      whereArgs: ["**"],
    );

    return KanaModel(_res[0]);
  }

  // _________________________WORDS_________________________
  static Future<Database> getWordsDB() async {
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

  static Future<Map<String, Object?>?> getEntry(String word) async {
    final Database _db = await getWordsDB();

    try {
      final List<Map<String, Object?>> lister = await _db.query(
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

    final Database _db = await getWordsDB();

    for (var i = 0; i < word.length; i++) {
      List<Map<String, Object?>> _res = await _db.query(
        "kanji",
        where: "letter = ?",
        whereArgs: [word[i]],
      );

      if (_res.isNotEmpty) kjs.add(_res.first);
    }

    return kjs;
  }

  // _________________________VISIT_________________________
  static Future<List> getBaseKanji() async {
    return jsonDecode(await rootBundle.loadString(KANJI_JSON_PATH));
  }

  static Future<bool> buildVisitedTable() async {
    Database _db = await getWordsDB();

    final bool _soundsTableExists = (await _db.rawQuery(
          "SELECT Count(*) FROM sqlite_master WHERE type='table' AND name='$VISITED_TABLE'",
        ))[0]["Count(*)"] ==
        1;

    if (!_soundsTableExists) {
      await _db.execute("DROP TABLE IF EXISTS $VISITED_TABLE");
      await _db.execute(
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

  static Future<void> visitEntry(String word, {int visitAdder = 2}) async {
    final Database _db = await getWordsDB();

    int visits = visitAdder;
    final List _l = (await _db
        .query(VISITED_TABLE, where: "visitedword = ?", whereArgs: [word]));
    if (_l.isNotEmpty) visits = visits + _l.first["visits"] as int;

    if (visits > 7) visits = 7;
    if (visits < 1) visits = 1;

    await _db.insert(
      VISITED_TABLE,
      {"visitedword": word, "visits": visits},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<int> getNumberVisited() async {
    final Database _db = await getWordsDB();
    return (await _db.query(VISITED_TABLE, columns: ["COUNT(*)"]))[0]
        ["COUNT(*)"] as int;
  }

  static Future<List<KanjiModel>> getVisitedWords({required int n}) async {
    final Database _db = await getWordsDB();

    final List<Map<String, Object?>> _lm = await _db.query(
      "$VISITED_TABLE, Words",
      where: "visitedword = word",
      orderBy: "RANDOM() * (1 + freq) * visits DESC",
      limit: n,
    );

    final int n1 = _lm.length;
    if (n1 < 2) return [];

    List<KanjiModel> _lk = [];
    for (var i = 0; i < n1; i++) {
      int x = i;
      int ind = i;
      while ((ind - x).abs() < 1) {
        x = Random().nextInt(n1);
      }
      _lk.add(KanjiModel(
        _lm[i],
        fakeMean: _lm[x]["mean"] as String,
      ));
    }

    return _lk;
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
      final String body =
          await file.readAsString(); // nothing to read causes exception
      return body.split("\n").where((element) => element != "").toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> writeBookmarks(List<String> _marks) async {
    (await _localBookmarkFile).writeAsString(_marks.join("\n"));
  }

  static Future<bool> checkBookmark(String title, String url) async {
    final List<String> _ls = await readBookmarks();
    for (String _l in _ls) {
      if (_l.isNotEmpty) {
        List<String> parts = _l.split(BM_SEP);
        if (url == parts[1]) return true;
      }
    }
    return false;
  }

  static Future<void> togglBookmark(String title, String url) async {
    List<String> _ls = await readBookmarks();
    final bool marked = await checkBookmark(title, url);
    final String saver = "$title$BM_SEP$url";
    if (!marked) {
      _ls.insert(0, saver);
    } else {
      _ls.remove(saver);
    }

    await writeBookmarks(_ls);
  }

  static Future<bool> updateBookmark(String title, String url) async {
    List<String> _ls = (await readBookmarks());

    for (var i = 0; i < _ls.length; i++) {
      if (_ls[i].split(BM_SEP)[0].difference(title) < 2 &&
          _ls[i].split(BM_SEP)[1].difference(url) < 3) {
        _ls[i] = "$title$BM_SEP$url";
        await writeBookmarks(_ls);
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
