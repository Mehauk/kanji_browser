import 'package:flutter/material.dart';
import 'package:kanji_browser/navigation/Navigator.dart';
import 'package:kanji_browser/theme/Theme.dart';

class BarBottom extends StatefulWidget {
  final ValueChanged<double> fullIdex;
  final idex0;
  const BarBottom({
    Key? key,
    required this.fullIdex,
    this.idex0,
  }) : super(key: key);

  @override
  _BarBottomState createState() => _BarBottomState();
}

class _BarBottomState extends State<BarBottom> {
  double axisF = 2;
  bool canOverride = false;

  void stater(double axis) {
    setState(() {
      canOverride = true;
      axisF = axis;
    });
    widget.fullIdex(axis);
  }

  @override
  Widget build(BuildContext context) {
    if (!canOverride) {
      axisF = widget.idex0;
    } else {
      canOverride = false;
    }
    final size = MediaQuery.of(context).size;

    ThemeData themer;
    if (currentTheme.currentTheme == ThemeMode.dark) {
      themer = CustomTheme.darkTheme;
    } else {
      themer = CustomTheme.lightTheme;
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        children: [
          Positioned(
            bottom: 0,
            child: CustomPaint(
              size: Size(size.width, 70),
              painter: _BarPainter(axisF, themer),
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
                    iky: (1 == axisF)
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    funky: stater,
                    idex: 1,
                    axis: axisF,
                    themer: themer,
                    dims: size,
                  ),
                  Bot(
                    iky: (2 == axisF) ? Icons.home : Icons.home_outlined,
                    funky: stater,
                    idex: 2,
                    axis: axisF,
                    themer: themer,
                    dims: size,
                  ),
                  Bot(
                    iky: (3 == axisF) ? Icons.language : Icons.language,
                    funky: stater,
                    idex: 3,
                    axis: axisF,
                    themer: themer,
                    dims: size,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class Bot extends StatelessWidget {
  final iky;
  final funky;
  final double idex;
  final axis;
  final themer;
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
    Color selected = themer.accentColor;
    Color use = themer.disabledColor;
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
      navigator.lightHouse(idex);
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
    return false;
  }
}
