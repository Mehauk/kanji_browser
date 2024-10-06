import 'package:flutter/material.dart';

class Palette {
  static ThemeData get lightTheme {
    Color primary = Colors.cyan;
    Color secondary = Colors.red.shade700;
    Color background = Colors.cyan;
    Color accent = Colors.cyan;
    Color accentOff = Colors.white70;
    Color accentSpecial = Colors.yellow.shade100;
    Color error = Colors.purpleAccent.shade700;
    Color offWhite = Colors.grey.shade300;
    Color text = Colors.black87;
    Color toping = Colors.black87;
    return ThemeData.light().copyWith(
      colorScheme: ColorScheme.light().copyWith(
        primary: accent,
        secondary: Color.fromARGB(255, 0, 178, 179),
        onSecondary: Color.fromARGB(255, 191, 255, 255),
        secondaryContainer: Colors.tealAccent,
        tertiary: Color.fromARGB(255, 191, 255, 255),
        onTertiary: Colors.tealAccent,
        surface: Colors.purple,
      ),
      cardColor: secondary,
      canvasColor: Color.fromARGB(
          255, 142, 201, 201), //Color.fromARGB(255, 0, 203, 204),
      dialogBackgroundColor: offWhite,
      primaryColorDark: toping,
      primaryColor: primary,
      primaryColorLight: offWhite,
      backgroundColor: background,
      scaffoldBackgroundColor: background,
      bottomAppBarColor: Color.fromARGB(255, 0, 203, 204),
      disabledColor: accentOff,
      errorColor: error,
      iconTheme: IconThemeData(color: offWhite),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 12,
        disabledElevation: 5,
        backgroundColor: Colors.amber,
        foregroundColor: Colors.black,
        splashColor: accent,
      ),
      appBarTheme: AppBarTheme(
        elevation: 0.0,
        iconTheme: IconThemeData(color: offWhite),
        actionsIconTheme: IconThemeData(color: accentSpecial),
      ),
      textTheme: TextTheme(
        headline1: TextStyle(
          color: text,
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w600,
          fontSize: 24,
        ),
        headline2: TextStyle(
          color: text,
          fontFamily: 'Montserrat',
          fontSize: 22,
        ),
        bodyText1: TextStyle(
          color: text,
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w300,
          fontSize: 15,
        ),
        bodyText2: TextStyle(
          color: text,
          fontFamily: 'NotoSerifJP',
          fontSize: 15,
        ),
        subtitle1: TextStyle(
          color: offWhite,
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w300,
          fontSize: 25,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    Color primary = Colors.grey.shade800;
    Color secondary = Color.fromARGB(255, 63, 63, 63);
    Color offWhite = Colors.grey.shade500;
    Color background = Colors.grey.shade800;
    Color accent = Colors.redAccent;
    Color accentOff = Colors.redAccent;
    Color accentSpecial = Colors.black38;
    Color error = Colors.purpleAccent.shade200;
    Color toping = Colors.white;
    Color text = Colors.white60;
    return ThemeData.dark().copyWith(
      colorScheme: ColorScheme.light().copyWith(
        primary: accent,
        secondary: Colors.teal.shade800,
        onSecondary: Colors.tealAccent.shade400,
        secondaryContainer: Colors.tealAccent,
        tertiary: Colors.tealAccent.shade400,
        onTertiary: Colors.tealAccent,
        surface: Color.fromARGB(255, 63, 63, 63),
      ),
      primaryColorDark: toping,
      cardColor: accentOff,
      dialogBackgroundColor: offWhite,
      primaryColor: primary,
      primaryColorLight: background,
      backgroundColor: background,
      scaffoldBackgroundColor: background,
      bottomAppBarColor: secondary,
      disabledColor: accentOff,
      errorColor: error,
      iconTheme: IconThemeData(color: accentOff),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 12,
        disabledElevation: 5,
        backgroundColor: Colors.amber,
        splashColor: accent,
      ),
      appBarTheme: AppBarTheme(
        color: background,
        elevation: 0.0,
        iconTheme: IconThemeData(color: accentOff),
        actionsIconTheme: IconThemeData(color: accentSpecial),
      ),
      textTheme: TextTheme(
        headline1: TextStyle(
          color: text,
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w600,
          fontSize: 24,
        ),
        headline2: TextStyle(
          color: text,
          fontFamily: 'Montserrat',
          fontSize: 22,
        ),
        bodyText1: TextStyle(
          color: text,
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w300,
          fontSize: 15,
        ),
        bodyText2: TextStyle(
          color: text,
          fontFamily: 'NotoSerifJP',
          fontSize: 15,
        ),
        subtitle1: TextStyle(
          color: text,
          fontFamily: 'Montserrat',
          fontWeight: FontWeight.w300,
          fontSize: 25,
        ),
      ),
    );
  }
}
