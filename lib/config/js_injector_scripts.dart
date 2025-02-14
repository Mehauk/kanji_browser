import 'dart:convert';
import 'dart:isolate';

import 'package:mecab_dart/mecab_dart.dart';

const extractPsScript = """
            var paragraphs = Array.from(document.querySelectorAll('p, div.p-novel__subtitle-episode, div#novel_ex')).filter(function(paragraph) {
              return !paragraph.querySelector('a');
            });
            var textArray = [];
            for (var i = 0; i < paragraphs.length; i++) {
              textArray.push(paragraphs[i].innerText);
            }
            JSON.stringify(textArray)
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
  var paragraphs = Array.from(document.querySelectorAll('p, div.p-novel__subtitle-episode, div#novel_ex')).filter(function(paragraph) {
    return !paragraph.querySelector('a');
  });
  const englishRegExp = /^[a-zA-Z0-9.,;!?()"'\\s]+\$/
  var tokensPP = ${jsonEncode(tokensPerParapgraph)};
  var previouslyClicked = null;
  for (let i = 0; i < tokensPP.length; i++) {
    paragraphs[i].innerText = '';
    var listNodes = tokensPP[i];
    var fontsize = parseFloat(window.getComputedStyle(paragraphs[i], null).getPropertyValue('font-size'));
    var bgcolor = window.getComputedStyle(paragraphs[i], null).getPropertyValue('background-color');
    listNodes.forEach(function(word) {
      var span = document.createElement('span');
      if (word.s == 'EOS' || word.s.includes('記号,空白,*,*')) {
        span.innerText = ' '
      } else {
        var ttext = word.s;
        if (englishRegExp.test(ttext)) ttext += ' ';
        span.innerText = ttext;
        if (ttext.trim() !== '') {
          span.onclick = function() {
            if (previouslyClicked !== null) {
              previouslyClicked.style.backgroundColor = bgcolor;
            }
            previouslyClicked = span;
            span.style.backgroundColor = 'rgba(0, 255, 125, .3)';
            Flutter.postMessage(word.s + "\t" + word.f.join(','));
          };
        }
      }
      span.style.cursor = 'pointer';
      span.style.fontSize = fontsize + 10 + 'px';
      span.style.fontWeight = '100';

      paragraphs[i].appendChild(span);
    });
  }
  """;

  details.p.send(editDomScript);
}
