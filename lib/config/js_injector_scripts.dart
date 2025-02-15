import 'dart:convert';
import 'dart:isolate';

import 'package:mecab_dart/mecab_dart.dart';

const extractPsScript = """
            const paragraphs = document.querySelectorAll('p, div, h1, h2, h3, h4, h5, h6');
            var textArray = [];
            var textNodesPerPArray = [];
            for (var i = 0; i < paragraphs.length; i++) {
              const nodeList = paragraphs[i].childNodes;
              const textNodes = Array.from(paragraphs[i].childNodes).filter(node => node.nodeType === Node.TEXT_NODE);
              textNodesPerPArray.push([...textNodes]);
              textArray.push([...textNodes.map(node => JSON.stringify(node.textContent))]);
              if (i < 26) console.log(textArray[0])
            }
            textArray
            """;

contructDomEditScript(({SendPort p, String s, Mecab m}) details) {
  final paragraphs = ((json.decode(details.s)) as List<dynamic>)
      .map((e) =>
          (e as List<dynamic>).map((s) => json.decode(s) as String).toList())
      .toList();
  List<List<List<Map<String, dynamic>>>> tokensPerTextNodePerParapgraph = [];
  for (var i = 0; i < paragraphs.length; i++) {
    List<List<Map<String, dynamic>>> tokensPerTextNode = [];
    for (var j = 0; j < paragraphs[i].length; j++) {
      final tokens = details.m.parse(paragraphs[i][j]);
      tokensPerTextNode.add(
        tokens.map((e) => {"s": e.surface, "f": e.features}).toList(),
      );
    }
    tokensPerTextNodePerParapgraph.add(tokensPerTextNode);
  }
  final editDomScript = """
  var englishRegExp = /^[a-zA-Z0-9.,;!?()"'\\s]+\$/
  var tokensPTPP = ${jsonEncode(tokensPerTextNodePerParapgraph)};
  var previouslyClicked = null;
  for (let i = 0; i < tokensPTPP.length; i++) {
    var bgcolor = window.getComputedStyle(paragraphs[i], null).getPropertyValue('background-color');
    for (let j = 0; j < tokensPTPP[i].length; j++){
      var tokensList = tokensPTPP[i][j];
      var tspan = document.createElement('span');
      tokensList.forEach(function(word) {
        var span = document.createElement('span');
        if (word.s == 'EOS' || word.s.includes('記号,空白,*,*') || word.s.includes('記号,一般,*,*,*,*,*')) {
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
        // span.style.textDecoration = "underline";

        tspan.appendChild(span);
      });
      
      // console.log(i, j, JSON.stringify(tspan))
      // console.log(JSON.stringify(textNodesPerPArray[i][j]))
      try {
        paragraphs[i].replaceChild(tspan, textNodesPerPArray[i][j]);
      } catch {}
    }
  }
  """;

  details.p.send(editDomScript);
}
