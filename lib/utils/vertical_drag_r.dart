import 'package:flutter/gestures.dart';

class VerticalDragR2 extends VerticalDragGestureRecognizer {
  @override
  //override rejectGesture here
  void rejectGesture(int pointer) {
    acceptGesture(pointer);
  }

  double dy = 0;

  void Function() pullDownCallBack = () {};

  @override
  GestureDragStartCallback? get onStart => (dd) {
        dy = 0;
      };

  @override
  GestureDragUpdateCallback? get onUpdate => (dd) {
        dy += dd.delta.dy;
      };

  @override
  GestureDragEndCallback? get onEnd => (dd) {
        if (dy > 40) pullDownCallBack();
      };
}
