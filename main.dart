import 'lexer.dart';
import 'parser.dart';
import 'dart:io';
void main() {
  stdin.lineMode = false;
  String file = File('main.poop').readAsStringSync();
	parse(Tokenizer(file + ']').getTokens().toList());
}