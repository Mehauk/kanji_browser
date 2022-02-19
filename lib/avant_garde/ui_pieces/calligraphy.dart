import 'package:flutter/material.dart';

class Calligraphy extends StatelessWidget {
  final String crown;
  final double dim;
  final Color stroke;
  final double x;
  final double y;
  const Calligraphy({
    Key? key,
    required this.crown,
    required this.dim,
    required this.stroke,
    this.x = 0,
    this.y = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(dim, dim),
      painter: _LetterPainter(dim / 120, x, y, stroke, crown),
    );
  }
}

class _LetterPainter extends CustomPainter {
  double x;
  double y;
  final scale;
  final Color stroke;
  final String crown;
  _LetterPainter(this.scale, this.x, this.y, this.stroke, this.crown);

  double doubler = 1;

  void berzerk(Path path, double x1, double y1, double x2, double y2) {
    path.quadraticBezierTo(
      x1 * scale * doubler,
      y1 * scale * doubler,
      x2 * scale * doubler,
      y2 * scale * doubler,
    );
  }

  Path newPath(double x1, double y1) {
    return Path()..moveTo(x1 * scale, y1 * scale);
  }

  // Letters
  void l(double x, double y, Canvas canvas, Paint paint) {
    // Based Left, push right if needed
    Path path3 = Path()..moveTo(x * scale, (y + 5) * scale);
    berzerk(path3, x + 30, y - 5, x + 20, y + 45);
    berzerk(path3, x + 10, y + 65, x + 20, y + 85);
    berzerk(path3, x + 10, y + 115, x + 10, y + 85);
    berzerk(path3, x + 20, y + 65, x, y + 5);
    path3.close();
    canvas.drawPath(path3, paint);
  }

  void K(double x, double y, Canvas canvas, Paint paint) {
    l(x, y, canvas, paint);

    Path path4 = Path()..moveTo((x + 40) * scale, (y + 5) * scale);
    berzerk(path4, x + 70, y - 5, x + 40, y + 25);
    berzerk(path4, x + 30, y + 35, x + 25, y + 55);
    berzerk(path4, x + 20, y + 65, x + 25, y + 40);
    berzerk(path4, x + 25, y + 15, x + 40, y + 5);
    path4.close();
    canvas.drawPath(path4, paint);

    Path path5 = Path()..moveTo((x + 40) * scale, (y + 80) * scale);
    berzerk(path5, x + 50, y + 120, x + 30, y + 90);
    berzerk(path5, x + 25, y + 65, x + 23, y + 90);
    berzerk(path5, x + 15, y + 55, x + 30, y + 65);
    berzerk(path5, x + 40, y + 75, x + 40, y + 80);
    path5.close();
    canvas.drawPath(path5, paint);
  }

  void b(double x, double y, Canvas canvas, Paint paint) {
    Path path6 = Path()..moveTo((x + 10) * scale, y * scale);
    berzerk(path6, x + 7, y + 60, x + 30, y + 65);
    berzerk(path6, x + 65, y + 90, x + 10, y + 105);
    berzerk(path6, x, y + 40, x + 10, y + 0);
    path6.close();
    canvas.drawPath(path6, paint);
  }

  void B(double x, double y, Canvas canvas, Paint paint) {
    b(x, y, canvas, paint);
    o(x, y - 50, canvas, paint);
  }

  void o(double x1, double y1, Canvas canvas, Paint paint) {
    Path path7 = Path()..moveTo((x1 + 20) * scale, (y1 + 53) * scale);
    berzerk(path7, x1 + 65, y1 + 80, x1 + 30, y1 + 105);
    berzerk(path7, x1 + 5, y1 + 100, x1 + 20, y1 + 60);
    path7.close();
    canvas.drawPath(path7, paint);
    doubler = 1;
  }

  void O(double x1, double y1, Canvas canvas, Paint paint) {
    x1 -= 25;
    y1 -= 105;
    Path path7 = Path()..moveTo((x1 + 40) * scale, (y1 + 108) * scale);
    berzerk(path7, x1 + 130, y1 + 160, x1 + 60, y1 + 210);
    berzerk(path7, x1 + 10, y1 + 200, x1 + 40, y1 + 120);
    path7.close();
    canvas.drawPath(path7, paint);
    doubler = 1;
  }

  void Z(double x, double y, Canvas canvas, Paint paint) {}

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = stroke;
    paint.style = PaintingStyle.fill;

    double spacer = 0;
    for (var i = 0; i < crown.length; i++) {
      if (crown[i] == "K") {
        spacer += 2 * scale;
        K(x + spacer, y, canvas, paint);
        spacer += 60 * scale;
      } else if (crown[i] == "B") {
        B(x + spacer, y, canvas, paint);
        spacer += 35 * scale;
      } else if (crown[i] == "b") {
        b(x + spacer, y, canvas, paint);
        spacer += 40 * scale;
      } else if (crown[i] == "o") {
        o(x + spacer, y, canvas, paint);
        spacer += 37 * scale;
      } else if (crown[i] == "O") {
        spacer += 7 * scale;
        O(x + spacer, y, canvas, paint);
        spacer += 60 * scale;
      } else if (crown[i] == "l" || crown[i] == "I") {
        l(x + spacer, y, canvas, paint);
        spacer += 20 * scale;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
