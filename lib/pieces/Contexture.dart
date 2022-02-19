import 'package:flutter/material.dart';

class Contexture extends StatelessWidget {
  final String kanji;
  final dim2;
  final double size;
  const Contexture({
    Key? key,
    required this.kanji,
    required this.size,
    this.dim2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: EdgeInsets.only(top: 10),
        decoration: BoxDecoration(border: Border(bottom: BorderSide())),
        child: Row(
          children: [
            Expanded(
              child: Center(
                child: Text(
                  kanji,
                  style: TextStyle(fontSize: size * 3),
                ),
              ),
              flex: 2,
            ),
            Expanded(
              child: Column(
                children: [
                  CoolRow(size: size, name: "Meaning:", disc: dim2[0]),
                  CoolRow(size: size, name: "Kun:", disc: dim2[1].sublist(1)),
                  CoolRow(size: size, name: "On:", disc: dim2[2].sublist(1)),
                ],
              ),
              flex: 8,
            ),
          ],
        ));
  }
}

class CoolRow extends StatelessWidget {
  final String name;
  final List<String> disc;
  final double size;
  const CoolRow({
    Key? key,
    required this.disc,
    required this.name,
    required this.size,
  }) : super(key: key);

  BoxDecoration decorator() {
    if (name == "meaning:") {
      return BoxDecoration();
    }
    return BoxDecoration(border: Border(top: BorderSide()));
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(name, style: TextStyle(fontSize: size)),
          flex: 3,
        ),
        Expanded(
          child: Container(
              decoration: decorator(),
              child: Text(disc.join(' '),
                  style: TextStyle(
                    fontSize: size,
                    fontWeight: FontWeight.bold,
                  ))),
          flex: 10,
        ),
      ],
    );
  }
}
