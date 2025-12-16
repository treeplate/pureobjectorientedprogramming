enum TokenType {
  PRINTC, INPUT, WHILE, NULL, // Keywords, all lowercase.
  VARIABLE, // Lowercase letter followed by a sequence of alphanumeric characters.
  CLASS, // Uppercase letter followed by a sequence of alphanumeric characters.
  LEFTBRACE, RIGHTBRACE, PERIOD, EQUALS, // Single-character tokens.
  EOF,
  DEBUG,
}

Map<String, TokenType> keywords = {
  "printc": TokenType.PRINTC,
  "input" : TokenType.INPUT,
  "while" : TokenType.WHILE,
  "null"  : TokenType.NULL,
};

Map<TokenType, String> debugTokens = {
  TokenType.LEFTBRACE : "{",
  TokenType.RIGHTBRACE: "}",
  TokenType.PERIOD    : ".",
  TokenType.EQUALS    : "=",
  TokenType.PRINTC    : "printc",
  TokenType.INPUT     : "input",
  TokenType.WHILE     : "while",
  TokenType.NULL      : "*null",
  TokenType.EOF       : "EOF",
  TokenType.DEBUG     : "*"
};

class Token {
  String value;
  TokenType type;
  final int line;
  Token(this.line, this.type, [this.value]);
  String toString() => debugTokens[type] ?? value;
}

class Tokenizer {
  final String string;
  int index = 0;
  int line = 1;
  Tokenizer(this.string);
  Iterable<Token> getTokens() sync* {
    while(string[index] != ']') {
      Token token = getToken();
      if(token != null) yield token;
      index++;
    }
    yield Token(line, TokenType.EOF);
  }
  Token getToken() {
    switch(string[index]) {
      case '{': return Token(line, TokenType.LEFTBRACE);
      case '}': return Token(line, TokenType.RIGHTBRACE);
      case '.': return Token(line, TokenType.PERIOD);
      case '=': return Token(line, TokenType.EQUALS);
      case '*': return Token(line, TokenType.DEBUG);
      case '\n':
        line++;
        return null;
      case '\t':
      case '\r':
      case ' ':
        return null;
      default:  return parseIdentifier();
    }
  }

  Token parseIdentifier() {
    String value = "";
    int initialIndex = index;
    if(isDigit) {
      throw "Digit at start of identifier is not allowed";
    }
    while(isAlphaNumeric) {
      value += string[index];
      index++;
    }
    index--;
    int lastIndex = index;
    index = initialIndex;
    if(value == "") throw "Unexpected ${string[index]} at start of token.";
    if(isLowercaseAlpha) {
      index = lastIndex;
      Token token = Token(line, keywords[value]);
      if(token.type == null) {
        token.type = TokenType.VARIABLE;
        token.value = value;
      }
      return token;
    }
    index = lastIndex;
    return Token(line, TokenType.CLASS, value);
  }
  bool get isLowercaseAlpha {
    return string[index].codeUnitAt(0) > 96 && string[index].codeUnitAt(0) < 123;
  }
  bool get isUppercaseAlpha {
    return string[index].codeUnitAt(0) > 64 && string[index].codeUnitAt(0) < 91;
  }
  bool get isDigit {
    return string[index].codeUnitAt(0) > 47 && string[index].codeUnitAt(0) < 58;
  }
  bool get isAlphaNumeric {
    return isDigit || isLowercaseAlpha || isUppercaseAlpha;
  }
}