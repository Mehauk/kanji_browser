import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/util/theme_getter.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/logo.dart';
import 'package:kanji_browser/avant_garde/ui_pieces/texting.dart';

class MeDrawer {
  static Drawer getDrawer(BuildContext context, Function toAbout) {
    ThemeData themer = ThemeProvider.get(context);
    return Drawer(
      backgroundColor: themer.primaryColorLight,
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pop(context);
          return false;
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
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
                onTap: () {
                  Navigator.pop(context);
                  toAbout();
                },
                title: Write('Click here for the'),
                subtitle: Heading('About page'),
              ),
              Container(
                height: 50,
              ),
              ListTile(
                title: Write('Contact info:'),
                subtitle: Write('Noor Qazi\nNoorQ7612123@gmail.com'),
              ),
              Container(
                height: 70,
              )
            ],
          ),
        ),
      ),
    );
  }
}
