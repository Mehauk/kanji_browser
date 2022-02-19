import 'package:flutter/material.dart';
import 'package:kanji_browser/theme/Texting.dart';
import 'package:kanji_browser/theme/Theme.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  final Function funky;
  const AboutPage(this.funky, {Key? key}) : super(key: key);

  void urlLaunch(String url) {
    try {
      launch(url);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return Container(
      height: double.infinity,
      width: double.infinity,
      child: Card(
        color: themer.scaffoldBackgroundColor,
        child: Stack(
          children: [
            Container(
              margin: EdgeInsets.fromLTRB(30, 70, 30, 0),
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
                    onTap: () =>
                        urlLaunch('http://www.edrdg.org/edrdg/licence.html'),
                  ),
                  Write('\nData from wikepedia comes from:'),
                  Heading(
                    'DBpedia',
                    onTap: () => urlLaunch('https://www.dbpedia.org/about/'),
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
              top: 40,
              right: 15,
              child: IconButton(
                onPressed: () => funky(),
                icon: Icon(
                  Icons.close,
                  size: 40,
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
