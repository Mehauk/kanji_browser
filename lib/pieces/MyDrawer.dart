import 'package:flutter/material.dart';
import 'package:kanji_browser/pieces/Logo.dart';
import 'package:kanji_browser/theme/Texting.dart';
import 'package:kanji_browser/theme/Theme.dart';

class MyDrawer extends StatelessWidget {
  final ValueChanged<bool> about;
  const MyDrawer({Key? key, required this.about}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: themer.primaryColorLight,
      child: ListView(
        children: [
          DrawerHeader(
            child: Row(
              children: [
                Logos(dim: 70, back: true, front: false),
                Container(
                  padding: EdgeInsets.fromLTRB(10, 50, 0, 0),
                  child: Row(
                    children: [
                      Titler('Kanji'),
                      Heading('Browser'),
                    ],
                  ),
                )
              ],
            ),
          ),
          ListTile(
            title: Heading('Greetings!'),
            subtitle: Write(
                'This app helps with the learning and retaining of Japanese words and characters'),
          ),
          ListTile(
            subtitle: Write(
                'It uses https://Jisho.org to print definitions onto the screen'),
          ),
          ListTile(
            subtitle: Row(
              children: [
                Write('To get started click \nthis icon'),
                Padding(
                  padding: EdgeInsets.only(left: 30),
                  child: Icon(
                    Icons.language,
                    color: themer.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            height: 40,
          ),
          ListTile(
            onTap: () => about(true),
            title: Heading('Click here for the'),
            subtitle: Write('About page'),
          ),
          Container(
            height: 50,
          ),
          ListTile(
            title: Heading('Contact:'),
            subtitle: Write('\nNoor Qazi\nNoorQ7612123@gmail.com'),
          ),
          Container(
            height: 70,
          )
        ],
      ),
    );
  }
}
