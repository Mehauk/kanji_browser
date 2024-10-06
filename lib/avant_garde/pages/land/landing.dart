import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/navigation/compass.dart';
import 'package:kanji_browser/avant_garde/pages/kanji_broswer.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/logo.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/play_buttons.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/remove_ads.dart';

enum GameIsle { Kana, Kanji }

class Land extends StatelessWidget {
  const Land({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: BoxConstraints(maxHeight: 900),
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

            // DisableAds Button
            if (KB.of(context).enableAds) RemoveAds(),

            // MiniGames
            Expanded(
              child: Container(
                constraints: BoxConstraints(maxWidth: 500),
                padding: const EdgeInsets.fromLTRB(30, 10, 30, 0),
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
                      Stack(
                        children: [
                          PlayButton(
                            "Kanji",
                            "漢字",
                            onpressed: () =>
                                Compass.of(context)!.toggleGame(GameIsle.Kanji),
                          ),
                        ],
                      ),
                      SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
