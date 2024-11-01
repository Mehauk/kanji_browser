import 'package:flutter/material.dart';
import 'package:mecab_dart/mecab_dart.dart';

void main() async {
  runApp(const Name());
}

class Name extends StatefulWidget {
  const Name({super.key});

  @override
  State<Name> createState() => _NameState();
}

class _NameState extends State<Name> {
  final m = Mecab();
  Future x = Future.delayed(const Duration(days: 1));

  @override
  void initState() {
    x = m.init("assets/ipadic", true);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: x,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            var jap = """
日本　では、たくさん　の　人　が　おべんとう　を　食べます。おべんとうやさん　や　コンビニ　には、いろいろな　おべんとう　が　うっています。　とても　べんり　です。

　　　わかい　お母さんたちは、のり　や　たまご　を　つかって　かわいい　おべんとう　を　つくります。子どもたちは、とても　すき　です。

　　　えき　には、「えき　べん」という　おべんとう　が　うっています。日本では　どこでも　おべんとう　が　あります。""";

            print(m.parse(jap));
            return Text(jap);
          }
          return Container();
        });
  }
}
