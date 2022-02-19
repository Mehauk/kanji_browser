import 'package:flutter/material.dart';

class BigSearch extends StatelessWidget {
  final origin;
  final ValueChanged<String> concocter;
  const BigSearch({
    Key? key,
    this.origin,
    required this.concocter,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        concocter(origin);
        return Future.value(false);
      },
      child: Container(
        width: double.infinity,
        height: double.infinity,
        child: Card(
          color: Colors.black87,
          child: Center(
            child: Column(
              children: [
                Flexible(
                  child: Container(
                    padding: EdgeInsets.all(15),
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          onPressed: () => concocter(origin),
                          icon: Icon(
                            Icons.close,
                            size: 35,
                            color: Colors.white54,
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                Flexible(
                  flex: 1,
                  child: Container(),
                ),
                Flexible(
                  flex: 2,
                  child: SearchField(
                    origin,
                    concocoteer: (value) => concocter(value),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SearchField extends StatefulWidget {
  final concoction;
  final ValueChanged<String> concocoteer;
  const SearchField(
    this.concoction, {
    Key? key,
    required this.concocoteer,
  }) : super(key: key);

  @override
  _SearchFieldState createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final myController = TextEditingController();

  @override
  void dispose() {
    myController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    myController.text = widget.concoction;

    return TextField(
      textAlign: TextAlign.center,
      onEditingComplete: () => widget.concocoteer(myController.text),
      controller: myController,
      autofocus: true,
      decoration: InputDecoration.collapsed(hintText: ''),
    );
  }
}
