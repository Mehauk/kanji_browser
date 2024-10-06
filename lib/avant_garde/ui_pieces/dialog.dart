import 'package:flutter/material.dart';
import 'package:kanji_browser/config/theme_getter.dart';

class DialogBase extends StatelessWidget {
  final String title;
  final List<String> body;
  final Widget? child;
  const DialogBase({
    Key? key,
    required this.title,
    this.body = const [],
    this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer = ThemeProvider.get(context);
    return Dialog(
      backgroundColor: themer.bottomAppBarColor,
      child: Container(
        constraints: BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: themer.textTheme.headline1!.copyWith(fontSize: 18),
                children: [
                  TextSpan(
                    text: title + "\n",
                    style: themer.textTheme.headline1!.copyWith(fontSize: 20),
                  ),
                  ...body.map((e) => TextSpan(text: e)).toList(),
                ],
              ),
            ),
            if (child != null) ...[
              const SizedBox(height: 15),
              child!,
            ],
          ],
        ),
      ),
    );
  }
}
