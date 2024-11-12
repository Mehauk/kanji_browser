import 'dart:convert';
import 'dart:isolate';

import 'package:kanji_browser/models/dictionary_entry.dart';
import 'package:mecab_dart/mecab_dart.dart';

const extractPsScript = """
            var paragraphs = document.querySelectorAll('p, div.p-novel__subtitle-episode, div#novel_ex');
            var textArray = [];
            for (var i = 0; i < paragraphs.length; i++) {
            textArray.push(paragraphs[i].innerText);
            }
            JSON.stringify(textArray)
            """;

const stickyHeaderScript = """
  var stickyElement = document.getElementById('stickyCurrentWord0011992');

  if (!stickyElement) {
    stickyElement = document.createElement('div');
    stickyElement.id = 'stickyCurrentWord0011992';
    stickyElement.style.position = 'sticky';
    stickyElement.style.top = '0';
    stickyElement.style.overflowY = 'scroll'; // Enable vertical scrolling
    stickyElement.style.backgroundColor = 'white'; // Adjust as needed
    stickyElement.style.padding = '8px 8px 0px 8px';
    stickyElement.style.boxShadow = '0 4px 15px rgba(0, 0, 0, 0.3)'; // Optional shadow
    stickyElement.style.zIndex = '1000'; // Ensure it's on top
    stickyElement.style.display = 'flex';
    stickyElement.style.alignItems = 'center';
    stickyElement.style.flexDirection = 'column';
    stickyElement.style.gap = '2px';
    stickyElement.style.backgroundColor = 'ghostwhite';

    stickyElement.onclick = function(e) {
      e.stopPropagation();
      stickyElement.innerHTML = '';
    };

    let touchStartY = 0;
    let touchEndY = 0;

    stickyElement.ontouchstart = function(e) {
      const touch = e.touches[0];
      touchStartY = touch.pageY;
    };

    stickyElement.ontouchend = function(e) {
      const touch = e.changedTouches[0];
      touchEndY = touch.pageY;

      const diffY = touchEndY - touchStartY;
      if (diffY < 0) {
        stickyElement.innerHTML = '';
      }
    };

    document.body.insertBefore(stickyElement, document.body.firstChild);
  }
  """;

const arrow = """
var arr = document.createElement('div');
arr.style.display = 'inline-block';
arr.style.padding = '3px';
arr.style.margin = '6px 0px 1px 0px';
arr.style.border = 'solid slategray';
arr.style.borderWidth = '0 3px 3px 0';
arr.style.transform = 'rotate(-135deg)';
stickyElement.appendChild(arr);
""";

contructDomEditScript(({SendPort p, String s, Mecab m}) details) {
  final paragraphs = List<String>.from(json.decode(json.decode(details.s)));

  List<List<Map<String, dynamic>>> tokensPerParapgraph = [];
  for (var i = 0; i < paragraphs.length; i++) {
    final tokens = details.m.parse(paragraphs[i]);
    tokensPerParapgraph.add(
      tokens.map((e) => {"s": e.surface, "f": e.features}).toList(),
    );
  }
  final editDomScript = """
  var paragraphs = document.querySelectorAll('p, div.p-novel__subtitle-episode, div#novel_ex');
  const englishRegExp = /^[a-zA-Z0-9.,;!?()"'\\s]+\$/
  var tokensPP = ${jsonEncode(tokensPerParapgraph)};
  for (let i = 0; i < tokensPP.length; i++) {
    paragraphs[i].innerText = '';
    var listNodes = tokensPP[i];
    var fontsize = parseFloat(window.getComputedStyle(paragraphs[i], null).getPropertyValue('font-size'));
    listNodes.forEach(function(word) {
      var span = document.createElement('span');
      if (word.s == 'EOS' || word.s.includes('記号,空白,*,*')) {
        span.innerText = ' '
      } else {
        var ttext = word.s;
        if (englishRegExp.test(ttext)) ttext += ' ';
        span.innerText = ttext;
        span.onclick = function() {
          Flutter.postMessage(word.s + "\t" + word.f.join(','));
        };
      }
      span.style.cursor = 'pointer';
      span.style.fontSize = fontsize + 10 + 'px';
      span.style.fontWeight = '100';

      paragraphs[i].appendChild(span);
    });
  }

  $stickyHeaderScript

  var midiv = document.createElement('div');
  midiv.style.textAlign = 'center';
  ${textAdder(text: "Click on a Japanese word to get started!", color: 'black', parent: 'midiv')}

  stickyElement.appendChild(midiv);

  $arrow
  """;

  details.p.send(editDomScript);
}

String textAdder({
  required String text,
  required String parent,
  String color = 'black',
  int fontSize = 24,
  String padding = '0px',
  String type = 'span',
}) {
  var s = [];
  s.add("var spaner = document.createElement('span');");
  s.add("spaner.style.color = '$color';");
  s.add("spaner.style.fontSize = '${fontSize}px';");
  s.add("spaner.style.padding = '$padding';");

  s.add("spaner.innerText = '${text.replaceAll('\'', "\\'")}';");
  s.add("$parent.appendChild(spaner);");
  return s.join("\n");
}

String createEntryToDomScript(DictionaryEntry entry) {
  List<String> scriptBuilder = [
    stickyHeaderScript,
    "var stickyElement = document.getElementById('stickyCurrentWord0011992');",
    "stickyElement.replaceChildren([]);",
  ];
  bool color = false;

  scriptBuilder.add("var pTop = document.createElement('div');");
  scriptBuilder.add("var pBot = document.createElement('div');");
  scriptBuilder.add("var pMean = document.createElement('div');");
  scriptBuilder.add("pMean.style.textAlign = 'center';");

  for (var i = 0; i < entry.letters.length; i++) {
    if (entry.letters[i] != entry.sounds[i]) {
      color = !color;
      scriptBuilder.add(textAdder(
          text: entry.letters[i],
          color: color ? 'darkmagenta' : 'darkslateblue',
          parent: 'pTop',
          fontSize: 26));
      scriptBuilder.add(textAdder(
          text: entry.sounds[i],
          color: color ? 'darkmagenta' : 'darkslateblue',
          parent: 'pBot'));
    } else {
      scriptBuilder
          .add(textAdder(text: entry.letters[i], parent: 'pTop', fontSize: 26));
      scriptBuilder.add(textAdder(text: entry.sounds[i], parent: 'pBot'));
    }
  }

  scriptBuilder.add(textAdder(
      text: entry.meanings.join("。 "), parent: 'pMean', fontSize: 18));

  scriptBuilder.add('stickyElement.appendChild(pTop);');
  scriptBuilder.add('stickyElement.appendChild(pBot);');
  scriptBuilder.add('stickyElement.appendChild(pMean);');

  for (var k in entry.kanjis) {
    scriptBuilder.add("var kb0 = document.createElement('div');");
    scriptBuilder.add("kb0.style.width = '100%';");
    scriptBuilder.add("kb0.style.display = 'flex';");
    scriptBuilder.add("kb0.style.alignItems = 'center';");
    scriptBuilder.add("kb0.style.border = '2px solid darkslateblue';");
    scriptBuilder.add("kb0.style.borderRadius = '4px';");

    scriptBuilder.add(
        textAdder(text: k.kanji, parent: 'kb0', fontSize: 26, padding: '2px'));

    scriptBuilder.add("var kb1 = document.createElement('div');");
    scriptBuilder.add("kb1.style.display = 'flex';");
    scriptBuilder.add("kb1.style.flexDirection = 'column';");
    scriptBuilder.add("kb1.style.marginLeft = '4px';");
    scriptBuilder.add("kb1.style.width = '90%';");
    scriptBuilder.add("kb1.style.height = '100%';");

    scriptBuilder.add("var kbON = document.createElement('div');");
    scriptBuilder.add("kbON.style.display = 'flex';");
    scriptBuilder.add(textAdder(text: 'ON', parent: 'kbON', fontSize: 16));
    scriptBuilder.add(textAdder(
        text: '_',
        parent: 'kbON',
        fontSize: 16,
        padding: '0 10px 0 0',
        color: 'white'));
    scriptBuilder.add(textAdder(
        text: k.onReading.join('。 '),
        parent: 'kbON',
        fontSize: 16,
        type: 'div'));
    scriptBuilder.add('kb1.appendChild(kbON);');

    scriptBuilder.add("var kbKUN = document.createElement('div');");
    scriptBuilder.add("kbKUN.style.display = 'flex';");
    scriptBuilder.add("kbKUN.style.borderTop = '1px solid darkslateblue';");
    scriptBuilder.add(textAdder(
        text: 'KUN',
        parent: 'kbKUN',
        fontSize: 16,
        padding: '0 10px 0 0',
        type: 'span'));
    scriptBuilder.add(textAdder(
        text: k.kunReadings.join('。 '),
        parent: 'kbKUN',
        fontSize: 16,
        type: 'div'));
    scriptBuilder.add("kbKUN.style.borderBottom = '1px solid darkslateblue';");
    scriptBuilder.add('kb1.appendChild(kbKUN);');

    scriptBuilder.add("var kbMEAN = document.createElement('div');");
    scriptBuilder.add("kbMEAN.style.display = 'flex';");
    scriptBuilder.add(textAdder(
        text: 'ENG',
        parent: 'kbMEAN',
        fontSize: 16,
        padding: '0 10px 0 0',
        type: 'span'));
    scriptBuilder.add(textAdder(
        text: k.meanings.join('。 '),
        parent: 'kbMEAN',
        fontSize: 16,
        type: 'div'));
    scriptBuilder.add('kb1.appendChild(kbMEAN);');

    scriptBuilder.add('kb0.appendChild(kb1);');
    scriptBuilder.add('stickyElement.appendChild(kb0);');
  }

  scriptBuilder.add(arrow);

  return scriptBuilder.join('\n');
}
