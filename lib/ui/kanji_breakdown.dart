import 'package:flutter/material.dart';
import 'package:kanji_browser/config/colors.dart';
import 'package:kanji_browser/controllers.dart/selected_word_controller.dart';
import 'package:kanji_browser/models/dictionary_entry.dart';

class KanjiBreakdown extends StatelessWidget {
  final DictionaryEntry? entry;

  const KanjiBreakdown(this.entry, {super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragEnd: (_) => selectedWordController.add(null),
      onTapUp: (_) => selectedWordController.add(null),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ghostWhite,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(12), // Rounded bottom left corner
            bottomRight: Radius.circular(12), // Rounded bottom right corner
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black
                  .withValues(alpha: 0.6), // Shadow color with opacity
              blurRadius: entry == null ? 2.0 : 5.0, // Spread of the shadow
              offset: Offset(0, entry == null ? 5.0 : 12),
              spreadRadius: 0, // Optional: spread of the shadow
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 4, width: MediaQuery.of(context).size.width),
            if (entry != null) _DictionaryView(entry!),
          ],
        ),
      ),
    );
  }
}

class _DictionaryView extends StatelessWidget {
  final DictionaryEntry entry;
  const _DictionaryView(this.entry);

  @override
  Widget build(BuildContext context) {
    final TextStyle? theme =
        Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 28);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      child: Column(
        children: _createEntry(theme),
      ),
    );
  }

  List<Widget> _createEntry(TextStyle? theme) {
    bool color = false;
    List<TextSpan> topChildren = [];
    List<TextSpan> botChildren = [];
    for (var i = 0; i < entry.letters.length; i++) {
      if (entry.letters[i] != entry.sounds[i]) {
        color = !color;
        topChildren.add(
          TextSpan(
            text: entry.letters[i],
            style: theme?.copyWith(
              color: color ? darkMagenta : Colors.redAccent,
            ),
          ),
        );
        botChildren.add(
          TextSpan(
            text: entry.sounds[i],
            style: theme?.copyWith(
              color: color ? darkMagenta : Colors.redAccent,
            ),
          ),
        );
      } else {
        topChildren.add(TextSpan(text: entry.letters[i]));
        botChildren.add(TextSpan(text: entry.sounds[i]));
      }
    }
    topChildren.add(const TextSpan(text: "\n"));
    botChildren.add(const TextSpan(text: "\n"));

    // populate main spans
    final List<TextSpan> mainSpans = [
      TextSpan(children: topChildren),
      TextSpan(children: botChildren),
      TextSpan(
          text: entry.meanings.join("; "),
          style: theme?.copyWith(fontSize: 14)),
    ];

    // create word reading
    final RichText mainText = RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: theme,
        children: mainSpans,
      ),
      textScaler: const TextScaler.linear(1.2),
    );

    return [
      mainText,
      const SizedBox(height: 8),
      ...entry.kanjis.map((e) => KanjiReadingView(e)),
      const SizedBox(height: 6),
      CustomPaint(painter: _UpCaretPainter(), size: const Size(32, 16)),
    ];
  }
}

class KanjiReadingView extends StatelessWidget {
  final KanjiEntry ke;
  const KanjiReadingView(this.ke, {super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(
          // left: BorderSide(color: ghostWhite),
          top: BorderSide(),
          right: BorderSide(),
          bottom: BorderSide(),
        ),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(6),
          bottomRight: Radius.circular(6),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Center(
              child: Text(
                ke.kanji,
                textScaler: const TextScaler.linear(2),
              ),
            ),
          ),
          Expanded(
            flex: 7,
            child: Column(
              children: [
                _TextDiv("Def", ke.meanings.join(";  ")),
                const Divider(height: 1, indent: 50, endIndent: 20),
                _TextDiv("On", ke.onReading.join(",  ")),
                const Divider(height: 1, indent: 50, endIndent: 20),
                _TextDiv("Kun", ke.kunReadings.join(",  ")),
              ],
            ),
          )
        ],
      ),
    );
  }
}

class _TextDiv extends StatelessWidget {
  final String type;
  final String text;
  const _TextDiv(this.type, this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Expanded(
              flex: 2,
              child: Text(
                type,
                textScaler: const TextScaler.linear(1),
                overflow: TextOverflow.fade,
              )),
          const SizedBox(width: 5),
          Expanded(
            flex: 15,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                text,
                textScaler: const TextScaler.linear(1),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpCaretPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.black54 // Set the color of the caret
      ..style = PaintingStyle.fill;

    Path path = Path()
      ..moveTo(size.width / 2, size.height / 4) // Top center of the caret
      ..lineTo(size.width * 0.25, size.height * 0.75) // Left bottom point
      ..lineTo(size.width * 0.75, size.height * 0.75) // Right bottom point
      ..close();

    canvas.drawPath(path, paint); // Draw the triangle on the canvas
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) {
    return false; // Only need to paint once
  }
}
