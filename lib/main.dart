import 'package:flutter/material.dart';
import 'package:kanji_browser/screens/browser.dart';
import 'package:kanji_browser/utils/data_cabinet.dart';
import 'package:kanji_browser/utils/file_cabinet.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DataCabinet().init();
  runApp(const KB());
}

class KB extends StatefulWidget {
  const KB({super.key});

  @override
  State<KB> createState() => _KBState();
}

class _KBState extends State<KB> {
  @override
  void dispose() {
    FileCabinet.closeDB();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: BrowserScreen(),
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
    );
  }
}
