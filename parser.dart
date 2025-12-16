import 'lexer.dart';
import 'dart:io';
bool debug = false;
void parse(List<Token> tokens) {
  if(tokens.any((t) => t.type == TokenType.DEBUG)) debug = true;
  TokenGetter getter = TokenGetter(tokens);
  Map<String, Class> program = {};
  while (getter.peek().type != TokenType.EOF && getter.peek().type != TokenType.DEBUG) {
    Class cl = parseClass(getter);
    program[cl.name] = cl;
  }
  Instance main = Instance(program['Main']);
  if(debug) print('START');
  main.run(program);
  if(debug) print("END");
  //print(main);
}

Class parseClass(TokenGetter getter) {
  if(getter.peek().type != TokenType.CLASS) {
    throw "No class name (${getter.peek()} instead) line ${getter.advance().line}";
  }
  String name = getter.advance().value;
  expectToken(TokenType.LEFTBRACE, getter);
  List<Statement> statements = [];
  while(getter.peek().type != TokenType.RIGHTBRACE) {
    statements.add(parseStatement(getter));
  }
  getter.advance();
  return Class(name, statements);
}

Statement parseStatement(TokenGetter getter) {
  switch(getter.peek().type) {
    case TokenType.PRINTC: 
      getter.advance();
      return PrintcStatement();
    case TokenType.INPUT: 
      return InputStatement(getter.advance().line);
    case TokenType.WHILE:
      int line = getter.peek().line;
      getter.advance();
      if(getter.peek().type != TokenType.VARIABLE) {
        throw "No variable name during while condition (line $line)";
      }
      String a = getter.advance().value;
      if(getter.peek().type != TokenType.VARIABLE && getter.peek().type != TokenType.NULL) {
        throw "No variable name during while condition (${getter.advance()} instead) (Line $line)";
      }
      String b = getter.advance().value;
      expectToken(TokenType.LEFTBRACE, getter);
      List<Statement> statements = [];
      while(getter.peek().type != TokenType.RIGHTBRACE) {
        statements.add(parseStatement(getter));
      }
      getter.advance();
      return WhileStatement(a, b, statements);
    case TokenType.VARIABLE:
      int line = getter.peek().line;
      String a = getter.advance().value;
      List<String> extensionsA = [];
      while(getter.peek().type == TokenType.PERIOD) {
        getter.advance();
        if(getter.peek().type != TokenType.VARIABLE) {
          throw "No variable name after . (line $line)";
        }
        extensionsA.add(getter.advance().value);
      }
      if(getter.peek().type != TokenType.EQUALS) {
        return ExecuteStatement(a, line);
      }
      getter.advance();
      if(getter.peek().type == TokenType.CLASS) {
        return InstantiateStatement(a, getter.advance().value, line);
      }
      if(getter.peek().type != TokenType.VARIABLE && getter.peek().type != TokenType.NULL) {
        throw "No variable/class name after =";
      }
      String b = getter.advance().value;
      List<String> extensionsB = [];
      while(getter.peek().type == TokenType.PERIOD) {
        getter.advance();
        if(getter.peek().type != TokenType.VARIABLE) {
          throw "No variable name after .";
        }
        extensionsB.add(getter.advance().value);
      }
      return SetStatement(a, b, extensionsA, extensionsB, line);
    default:
      throw "${getter.advance()} not expected as start of statement";
  }
}

void expectToken(TokenType token, TokenGetter getter) {
  if(getter.peek().type != token) {
    throw "Unexpected ${getter.advance()}";
  }
  getter.advance();
}

class Scope {
  Scope(this.instance);
  final Instance instance;
  Map<String, Instance> variables = {};
  void add(String name, Instance value, int line) {
    if(name == 'a' && instance.type.name == "Main") {
      //print('A set in Main (line $line)');
    }
    variables[name] = value;
  }
  Instance getValue(String name) => variables[name];
}

class Class {
  final List<Statement> statements;
  final String name;
  Class(this.name, this.statements);
  String toString() => "$name {\n${statements.join('\n')}\n}";
}

class Instance {
  final Class type;
  Scope scope;
  Instance(this.type) { 
    scope = Scope(this);
  }
  void run(Map<String, Class> classes) {
    if(debug) print('new ${type.name} called');
    for(Statement statement in type.statements) {
      statement.run(scope, classes);
    }
  }
  int getN() {
    Instance o = this;
    int c = 0;
    while(o != null) {
      c++;
      o = o.scope.getValue('a');
    }
    return c;
  }
  String toString() => "${type.name}${Map.from(scope.variables)..remove('a')}(${getN()})";
}

abstract class Statement {
  void run(Scope scope, Map<String, Class> classes);
}
class PrintcStatement extends Statement {
  String toString() => 'printc';
  void run(Scope scope, Map<String, Class> classes) {
    int n = scope.getValue('i').getN();
    if(debug) {
      print('printing $n (${String.fromCharCode(n)})');
    } else {
      stdout.write(String.fromCharCode(n));
    }
  }
}
class InputStatement extends Statement {
  InputStatement(this.line);
  String toString() => 'input';
  final int line;
  void run(Scope scope, Map<String, Class> classes) {
    scope.add('o', Instance(Class('_InputNumber', [])), line);
    Instance ol = scope.getValue('o');
    int n = stdin.readByteSync();
    while(n > 1) {
      n--;
      ol.scope.add('a', Instance(Class('_InputNumber', [])), line);
      ol = ol.scope.getValue('a');
    }
    if(debug) print('got $n (${String.fromCharCode(n)})');
  }
}
class WhileStatement extends Statement {
  WhileStatement(this.a, this.b, this.statements);
  final String a;
  final String b;
  final List<Statement> statements; 
  String toString() => 'while($a == $b) {\n${statements.join('\n')}\n}';
  void run(Scope scope, Map<String, Class> classes) {
    if(debug) print('while statement reached (\'while $a $b\')');
    while(scope.getValue(a) == scope.getValue(b)) {
      for(Statement statement in statements) {
        statement.run(scope, classes);
      }
    }
  }
}
class ExecuteStatement extends Statement {
  final String a;
  final int line;
  ExecuteStatement(this.a, this.line);
  String toString() => '$a()';
  void run(Scope scope, Map<String, Class> classes) {
    if(debug) print('executing $a(${scope.getValue(a)}) line $line');
    if(scope.getValue(a) == null) throw "Line $line, tried executing null (variable $a)";
    scope.getValue(a).run(classes);
  }
}
class InstantiateStatement extends Statement {
  final String className;
  final String a;
  final int line;
  InstantiateStatement(this.a, this.className, this.line);
  String toString() => '$a = $className()';
  void run(Scope scope, Map<String, Class> classes) {
    if(debug) print('making new $className (set to $a) (line $line)');
    scope.add(a, Instance(classes[className]), line);
  }
}
class SetStatement extends Statement {
  final String a;
  final String b;
  final List<String> extensionsB;
  final List<String> extensionsA;
  final int line;
  SetStatement(this.a, this.b, this.extensionsA, this.extensionsB, this.line);
  String toString() => '$a = $b';
  void run(Scope scope, Map<String, Class> classes) {
    if(debug) print('setting on line $line');
    int x = 1;
    String last = a;
    Instance scopeA = scope.instance;
    for(String extension in [a] + extensionsA) {
      if(x <= extensionsA.length) {
        //print('BABY SHARK DOO DOO DOO DOO DOO DOO');
        scopeA = scopeA.scope.getValue(extension);
      } else {
        //print("NEW LAST!!! $extension");
        last = extension;
      }
      x++;
    }
    Instance scopeB = scope.instance;
    for(String extension in [b] + extensionsB) {
      Instance reserve = scopeB;
      scopeB = scopeB.scope.getValue(extension);
      if(scopeB == null && extension != ([b]+extensionsB).last) {
        throw "${reserve.type.name} does not have '$extension' property";
      }
    }
    scopeA.scope.add(last, scopeB, line);
  }
}

class TokenGetter {
  int current = 0;
  final List<Token> tokens;
  TokenGetter(this.tokens);
  Token peek() {
    return tokens[current];
  }
  bool isAtEnd() {         
    return current >= tokens.length;
  }
  Token advance() {                               
    current++;
    //print(tokens[current - 1].lexeme);                                           
    return tokens[current - 1];              
  }
}