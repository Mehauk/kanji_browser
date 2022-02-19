import 'package:flutter/material.dart';
import 'package:kanji_browser/pieces/Calligraphy.dart';
import 'package:kanji_browser/theme/Theme.dart';

class Logos extends StatelessWidget {
  final double dim;
  final bool back;
  final bool front;
  final IconData? icon;
  const Logos({
    Key? key,
    required this.dim,
    required this.back,
    required this.front,
    this.icon,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }
    return Stack(
      children: [
        if (back)
          CustomPaint(
            size: Size(dim, dim),
            painter: _BigPainter(themer),
          ),
        if (front)
          Calligraphy(
            crown: "KB",
            dim: dim,
            stroke: Colors.black87,
            x: 10,
            y: 15,
          ),
        if (icon != null)
          Positioned(
            left: dim / 3,
            top: dim / 2,
            child: Container(
              child: Icon(
                icon,
                color: themer.colorScheme.primary,
                size: dim / 3,
              ),
            ),
          )
      ],
    );
  }
}

class _BigPainter extends CustomPainter {
  final ThemeData themer;
  _BigPainter(this.themer);
  @override
  void paint(Canvas canvas, Size size) {
    void arc(double x, double y, Path path2, {bool clock = false}) {
      path2.arcToPoint(
        Offset(x, y),
        radius: Radius.circular(10.0),
        clockwise: clock,
      );
    }

    void shadow(Path path) {
      canvas.drawShadow(path, themer.colorScheme.primary, 5, true);
    }

    double x = size.width * 0.1;
    double y = size.height / 2;

    double xFactor = size.width / 6;
    double yFactor = size.height / 5;

    Paint paint = Paint()..color = themer.cardColor;
    paint.style = PaintingStyle.fill;

    Path path = Path()..moveTo(x, y);

    arc(size.width * 0.9, y, path, clock: true);
    canvas.drawPath(path, paint);
    path.close();

    x = 0.0;
    Path path1 = Path()..moveTo(x, y);
    paint.color = themer.dialogBackgroundColor;

    arc(xFactor, y + yFactor, path1);
    arc(xFactor * 2, y + yFactor * 2, path1);
    arc(xFactor * 4, y + yFactor * 2, path1);
    arc(xFactor * 5, y + yFactor, path1);
    arc(xFactor * 6, y, path1);

    path1.close();
    shadow(path1);
    canvas.drawPath(path1, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
