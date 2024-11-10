import 'package:flutter/material.dart';
import 'package:kanji_browser/config/colors.dart';

class TopSearchBar extends StatelessWidget {
  final TextEditingController? searchController;
  final void Function(String) onSubmit;

  static const border = OutlineInputBorder(
    borderSide: BorderSide(color: darkMagenta),
    borderRadius: BorderRadius.all(Radius.circular(8)),
  );

  const TopSearchBar({
    super.key,
    required this.onSubmit,
    this.searchController,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: searchController,
      decoration: const InputDecoration(
        hintText: 'Search or paste a URL',
        filled: true,
        fillColor: Colors.white,
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        contentPadding: EdgeInsets.symmetric(horizontal: 6),
      ),
      onSubmitted: onSubmit,
      enableInteractiveSelection: true,
    );
  }
}

class TabsButton extends StatelessWidget {
  final String text;

  const TabsButton(this.text, {super.key});
  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: darkMagenta),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      child: SizedBox(width: 30, height: 30, child: Center(child: Text(text))),
    );
  }
}
