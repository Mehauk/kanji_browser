import 'package:flutter/material.dart';
import 'package:kanji_browser/config/theme_getter.dart';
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
                    'This app helps with the learning and practicing of Japanese words and characters'),
              ),
              ListTile(
                subtitle: Row(
                  children: [
                    Write('To get started click \nthis icon'),
                    Padding(
                      padding: EdgeInsets.only(left: 30),
                      child: Icon(
                        Icons.menu_book,
                        color: themer.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              ListTile(
                onTap: () {
                  Navigator.pop(context);
                  toAbout();
                },
                title: Write('Click here for the'),
                subtitle: Heading('About page'),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
