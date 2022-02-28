import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/util/theme_getter.dart';
import 'package:kanji_browser/avant_garde/repository/compass.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({Key? key}) : super(key: key);

  void urlLaunch(String url) {
    try {
      launch(url);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);
    return WillPopScope(
      onWillPop: () async {
        Compass.of(context)!.toggleAbout();
        return false;
      },
      child: Container(
        height: double.infinity,
        width: double.infinity,
        child: Card(
          margin: EdgeInsets.zero,
          color: themer.bottomAppBarColor,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Stack(
              children: [
                Container(
                  margin: const EdgeInsets.fromLTRB(30, 60, 30, 5),
                  child: ListView(
                    children: [
                      Center(
                        child: Titler('About'),
                      ),
                      Write(
                          '\nThe applicationg uses the following dictionary files:'),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Heading(
                            'JMdict',
                            onTap: () => urlLaunch(
                                'http://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project'),
                          ),
                          Heading(
                            'Kanjidic2',
                            onTap: () => urlLaunch(
                                'http://www.edrdg.org/wiki/index.php/KANJIDIC_Project'),
                          ),
                        ],
                      ),
                      Write('These files belong to:'),
                      Heading(
                        'Electronic Dictionary Research and Development Group',
                        onTap: () => urlLaunch('http://www.edrdg.org/'),
                      ),
                      Write('These files are licensed under:'),
                      Heading(
                        'This Licence',
                        onTap: () => urlLaunch(
                            'http://www.edrdg.org/edrdg/licence.html'),
                      ),
                      Write('\nData from wikepedia comes from:'),
                      Heading(
                        'DBpedia',
                        onTap: () =>
                            urlLaunch('https://www.dbpedia.org/about/'),
                      ),
                      Write('this is under the dual licence:'),
                      Heading(
                        'Creative Commons Attribution-ShareAlike 3.0',
                        onTap: () => urlLaunch(
                            'https://en.wikipedia.org/wiki/Wikipedia:Text_of_Creative_Commons_Attribution-ShareAlike_3.0_Unported_License'),
                      ),
                      Write('and'),
                      Heading(
                        'GNU Free Documentation License.',
                        onTap: () => urlLaunch(
                            'https://en.wikipedia.org/wiki/Wikipedia:Text_of_the_GNU_Free_Documentation_License'),
                      ),
                      Write(
                          '\n The application uses the following online dictionary:'),
                      Heading(
                        'jisho.org',
                        onTap: () => urlLaunch('https://jisho.org/'),
                      )
                    ],
                  ),
                ),
                Positioned(
                  top: 100,
                  right: 15,
                  child: IconButton(
                    onPressed: () => Compass.of(context)!.toggleAbout(),
                    icon: Icon(
                      Icons.close,
                      size: 40,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
