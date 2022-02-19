import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/about/about.dart';
import 'package:kanji_browser/avant_garde/pages/land/anchor.dart';

enum island { Anchor }

class Paginator extends MaterialPage {
  final island isle;
  Paginator(this.isle, {required Widget child}) : super(child: child);

  static Paginator anchor(int i) => Paginator(island.Anchor, child: Anchor(i));
  static Paginator about() => Paginator(island.Anchor, child: AboutPage());

  @override
  bool operator ==(Object that) {
    return (that is Paginator && this.isle == that.isle);
  }

  @override
  int get hashCode => isle.hashCode;

  @override
  String toString() {
    return isle.name;
  }
}
