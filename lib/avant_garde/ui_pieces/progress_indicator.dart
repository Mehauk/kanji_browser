import 'package:flutter/material.dart';

class CenteredCPI extends StatelessWidget {
  const CenteredCPI({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(child: CircularProgressIndicator());
  }
}

class SiteCPI extends StatelessWidget {
  const SiteCPI({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(5),
        width: 30,
        height: 30,
        child: CircularProgressIndicator(
          color: Theme.of(context).disabledColor,
        ),
      ),
    );
  }
}
