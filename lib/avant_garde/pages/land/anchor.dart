import 'package:flutter/material.dart';

class Anchor extends StatelessWidget {
  Anchor({
    Key? key,
    this.actions,
    this.title,
    this.drawer,
    this.leading,
    required this.pageIdex,
    this.body,
  }) : super(key: key);

  final int pageIdex;
  final List<Widget>? actions;
  final Widget? title;
  final Drawer? drawer;
  final Widget? body;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //appBar
      appBar: AppBar(
        title: title,
        centerTitle: true,
        actions: actions,
        leading: leading,
      ),

      //Stuff inside scaffold
      body: body,

      //drawer
      drawer: drawer,
    );
  }
}
