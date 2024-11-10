// ignore_for_file: constant_identifier_names

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:kanji_browser/models/sounds.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path;

typedef TabRecord = ({
  int id,
  String currentUrl,
  String title,
  int historyCount,
  double offset,
});

abstract class FileCabinet {
  static const String KANA_JSON_PATH = "assets/data/kana.json";
  static const String KANJI_JSON_PATH = "assets/data/kanji.json";
  static const String WORDS_DB_PATH = "assets/data/words.sqlite3";
  static const String TABS_TABLE = "Tabs";
  static const String SOUNDS_TABLE = "Sounds";
  static const String VISITED_TABLE = "Visited";

  static const int TOTAL_SOUNDS = 215;

  static Database? db_;
  static List<TabRecord>? _tabs;

  static Future<Database> _getDB() async {
    if (db_ != null) return db_!;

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
    db_ = await openDatabase(dbPath);
    await buildVisitedTable();
    await buildTabsTable();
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
      await db.execute(
        "CREATE TABLE $VISITED_TABLE (visitedword TEXT PRIMARY KEY, visits INT)",
      );
    }

    return true;
  }

  static Future<void> visitEntry(String word, {int visitAdder = 2}) async {
    final Database db = await _getDB();

    int visits = visitAdder;
    final List l = await db
        .query(VISITED_TABLE, where: "visitedword = ?", whereArgs: [word]);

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
    return (await db.query(VISITED_TABLE, columns: ["COUNT(*)"]))[0]["COUNT(*)"]
        as int;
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

  // _________________________TABS_________________________
  static Future<bool> buildTabsTable() async {
    Database db = await _getDB();

    final bool soundsTableExists = (await db.rawQuery(
          "SELECT Count(*) FROM sqlite_master WHERE type='table' AND name='$TABS_TABLE'",
        ))[0]["Count(*)"] ==
        1;

    if (!soundsTableExists) {
      await db.execute("DROP TABLE IF EXISTS $TABS_TABLE");
      await db.execute(
        """CREATE TABLE $TABS_TABLE (
        id INTEGER PRIMARY KEY,
        currentUrl TEXT NOT NULL,
        title TEXT NOT NULL,
        historyCount INT DEFAULT 0,
        offset DOUBLE DEFAULT 0
        );""",
      );
    }

    return true;
  }

  static Future<List<TabRecord>> getTabs() async {
    _tabs ??= await _readTabs();
    return _tabs!;
  }

  static Future<List<TabRecord>> _readTabs() async {
    final db = await _getDB();
    final List<Map<String, dynamic>> maps = await db.query(TABS_TABLE);

    return List.generate(maps.length, (i) {
      return (
        id: maps[i]['id'] as int,
        currentUrl: maps[i]['currentUrl'] as String,
        title: maps[i]['title'] as String,
        historyCount: maps[i]['historyCount'] as int,
        offset: maps[i]['offset'] as double
      );
    });
  }

  static Future<TabRecord> insertTab({
    required String currentUrl,
    required String title,
    int historyCount = 0,
    double offset = 0,
  }) async {
    final db = await _getDB();
    final id = await db.insert(
      'Tabs',
      {
        'currentUrl': currentUrl,
        'title': title,
        'historyCount': historyCount,
        'offset': offset,
      },
    );
    final tab = (
      id: id,
      currentUrl: currentUrl,
      title: title,
      historyCount: historyCount,
      offset: offset,
    );

    _tabs ??= await _readTabs();

    _tabs!.add(tab);

    return tab;
  }

  static Future<int> updateTab(TabRecord tab) async {
    final db = await _getDB();

    _tabs ??= await _readTabs();
    int index = _tabs!.indexWhere((t) => t.id == tab.id);

    // If the tab exists, update the record
    if (index != -1) {
      _tabs![index] = tab;

      int? tabId = tab.id;
      return await db.update(
        'tabs',
        {
          'id': tab.id,
          'currentUrl': tab.currentUrl,
          'title': tab.title,
          'historyCount': tab.historyCount,
          'offset': tab.offset,
        },
        where: 'id = ?',
        whereArgs: [tabId],
      );
    }
    return -1;
  }

  static Future<void> removeTab(int id) async {
    final db = await _getDB();
    final id_ = await db.delete(TABS_TABLE, where: "id = ?", whereArgs: [id]);
    _tabs ??= await getTabs();
    final index = _tabs!.indexWhere((t) => t.id == id_);
    if (index != -1) _tabs!.removeAt(index);
  }
}
