import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/navigation/compass.dart';
import 'package:kanji_browser/config/config.dart';

class BarBottom extends StatelessWidget {
  final double idex0;
  final ThemeData themer;
  const BarBottom({
    Key? key,
    required this.idex0,
    required this.themer,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    if (size.width > Configuration.MAX_WIDTH)
      size = Size(Configuration.MAX_WIDTH, size.height);

    final Compass compass = Compass.of(context)!;

    void stater(double idex) => compass.togglePage(idex.toInt());

    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: Configuration.MAX_WIDTH),
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              child: CustomPaint(
                size: Size(size.width, 70),
                painter: _BarPainter(idex0, themer),
              ),
            ),
            Positioned(
              bottom: 0,
              child: Container(
                width: size.width,
                padding: EdgeInsets.all(10),
                height: 70,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Bot(
                      iky: (1 == idex0)
                          ? Icons.bookmarks
                          : Icons.bookmarks_outlined, //Bookmarks
                      funky: stater,
                      idex: 1,
                      axis: idex0,
                      themer: themer,
                      dims: size,
                    ),
                    Bot(
                      iky: (2 == idex0)
                          ? Icons.home
                          : Icons.home_outlined, //Home
                      funky: stater,
                      idex: 2,
                      axis: idex0,
                      themer: themer,
                      dims: size,
                    ),
                    Bot(
                      iky: (3 == idex0)
                          ? Icons.menu_book
                          : Icons.menu_book, //Reader
                      funky: stater,
                      idex: 3,
                      axis: idex0,
                      themer: themer,
                      dims: size,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Bot extends StatelessWidget {
  final iky;
  final funky;
  final double idex;
  final axis;
  final ThemeData? themer;
  final dims;
  const Bot(
      {Key? key,
      this.iky,
      this.funky,
      required this.idex,
      this.axis,
      this.themer,
      this.dims})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color selected = themer!.colorScheme.surface;
    Color use = themer!.disabledColor;
    double size = 24.0;
    List<double> pads = [0, 0, 0, 30];
    if (idex == axis) {
      use = selected;
      size = 30.0;
    }

    if (idex == 1) {
      pads[0] += 18;
    } else if (idex == 3) {
      pads[2] += 18;
    }

    void screening() {
      funky(idex);
    }

    return Card(
      color: Colors.transparent,
      elevation: 0,
      child: IconButton(
          padding: EdgeInsets.fromLTRB(pads[0], pads[1], pads[2], pads[3]),
          iconSize: size,
          color: use,
          icon: Icon(iky),
          onPressed: (idex == axis)
              ? null
              : () {
                  screening();
                }),
    );
  }
}

class _BarPainter extends CustomPainter {
  double axis;
  ThemeData themer;
  _BarPainter(this.axis, this.themer);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = themer.bottomAppBarColor;
    paint.style = PaintingStyle.fill;
    Path path = Path()..moveTo(0, 10 * axis);
    path.quadraticBezierTo(
        size.width * 0 * axis, 0, size.width * (axis / 4 - 0.15), 0);
    path.quadraticBezierTo(size.width * (axis / 4 - 0.1 + 0.1), 0,
        size.width * (axis / 4 - 0.1), 20);
    path.arcToPoint(
      Offset(size.width * (axis / 4 + 0.1), 20),
      radius: Radius.circular(10.0),
      clockwise: false,
    );
    path.quadraticBezierTo(size.width * (axis / 4 + 0.1 - 0.1), 0,
        size.width * (axis / 4 + 0.15), 0);
    path.quadraticBezierTo(size.width, 0, size.width, (40 - 10 * axis));
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    canvas.drawShadow(path, themer.colorScheme.primary, 5, true);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
