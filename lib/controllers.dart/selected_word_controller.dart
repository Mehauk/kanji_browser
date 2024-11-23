import 'dart:async';
import 'package:kanji_browser/models/dictionary_entry.dart';

final StreamController selectedWordController =
    StreamController<DictionaryEntry?>.broadcast();
