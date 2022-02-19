import 'package:flutter/material.dart';
import 'package:kanji_browser/avant_garde/pages/about/about.dart';
import 'package:kanji_browser/avant_garde/pages/bookmarks/bookmarks.dart';
import 'package:kanji_browser/avant_garde/pages/land/anchor.dart';
import 'package:kanji_browser/avant_garde/pages/site/site_reader.dart';

enum island { Anchor, Book, Web, About }

class Paginator extends Container {
  final island isle;
  Paginator(this.isle, {required Widget child}) : super(child: child);

  static Paginator anchor() => Paginator(island.Anchor, child: Anchor());
  static Paginator bookmarks() => Paginator(island.Book, child: BookMark());
  static Paginator siteReader() => Paginator(island.Web, child: SiteReader());
  static Paginator about() => Paginator(island.About, child: AboutPage());

  @override
  // ignore: invalid_override_of_non_virtual_member
  bool operator ==(Object that) {
    return (that is Paginator && this.isle == that.isle);
  }

  @override
  // ignore: invalid_override_of_non_virtual_member
  int get hashCode => isle.hashCode;
}
