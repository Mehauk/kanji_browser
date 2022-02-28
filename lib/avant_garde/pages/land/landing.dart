import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/repository/compass.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/logo.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/play_buttons.dart';

enum GameIsle { Kana, Kanji }

class Land extends StatelessWidget {
  const Land({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      width: double.infinity,
      child: Column(
        children: [
          // Logo
          Logos(dim: 100, back: true, front: true),
          SizedBox(height: 20),

          // Level
          Container(
            width: 300,
            padding: const EdgeInsets.fromLTRB(50, 0, 50, 0),
            child: MainExpBar(),
          ),

          // MiniGames
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(30, 20, 30, 0),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Kana Button
                    PlayButton(
                      "Hiragana - Katakana",
                      "ひらがな - カタカナ",
                      onpressed: () =>
                          Compass.of(context)!.toggleGame(GameIsle.Kana),
                    ),
                    SizedBox(height: 12),

                    // Kanji Button
                    PlayButton(
                      "Kanji",
                      "漢字",
                      onpressed: () =>
                          Compass.of(context)!.toggleGame(GameIsle.Kanji),
                    ),
                    SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ),

          SizedBox(height: 90),
        ],
      ),
    );
  }
}
