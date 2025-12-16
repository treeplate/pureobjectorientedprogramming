Classes are declared by a sequence of alphanumeric characters (capital letter first) (not inside another class) followed by a {.
<br>note: spaces, tabs, and other whitespace are used to separate tokens, nothing else.<br>
Classes have variables, whose names are sequences of alphanumeric characters (lowercase letter first).
Class Main gets instantiated and ran at the start of the program.
Symbol } ends a list of statements. `null` is what variables are initialised to.
Inside classes are statements of the following types:

- `printc` Pseudo-code for what this does below:
```
_o = i;
_c = 0;
while(_o != null) {
  _c++;
  _o = _o.a;
}
printcharactercode(_c);
```
- `input` Pseudo-code for what this does below:
```
_ol = o;
_n = inputn(); // (as in, set _n to character code of character inputted)
while(_n > 0) {
  _n--;
  if(_ol == null) {
    o = Obj();
    _ol = o;
  } else {
    _ol.a = Obj();
    _ol = _ol.a;
  }
}
```
- `<a>[.<x>]* = <b>[.<y>]*` sets `<a>` variable to `<b>` variable
- `<a>` runs code in `<a>` variable
- `<a> = <Class>` sets `<a>` variable to a new object of type `<Class>`
- `while <a> <b> { <statements> }` while `<a>` equals `<b>` run `<statements>`