fn below(n: int64, top: int64) -> bool {
  return n < top;
}

fn test(p: Pair*) -> int64 {
  var a: int64 = 0;
  var b: int64 = 10;
  while (a < b) {
    a = a + 3;
  }
  say_int(a);
  var u: uint32 = 0;
  var w: uint32 = 7;
  while (u < w) {
    u = u + 2;
  }
  say_int((int64)u);
  var i: int64 = 0;
  var odd: int64 = 0;
  while (i != 20) {
    i = i + 1;
    if (i % 2 == 0) {
      continue;
    }
    odd = odd + i;
  }
  say_int(odd);
  var x: int64 = 0;
  var y: int64 = 0;
  while (x < 5 && y < 3) {
    x = x + 1;
    y = y + 1;
  }
  say_int(x * 10 + y);
  x = 0;
  y = 0;
  while (x < 2 || y < 4) {
    x = x + 1;
    y = y + 1;
  }
  say_int(x * 10 + y);
  var going: bool = true;
  var n: int64 = 0;
  while (going) {
    n = n + 1;
    going = n < 6;
  }
  say_int(n);
  n = 0;
  while (!(n >= 4)) {
    n = n + 1;
  }
  say_int(n);
  n = 0;
  while (below(n, 9)) {
    n = n + 4;
  }
  say_int(n);
  n = 0;
  while (true) {
    n = n + 1;
    if (n == 7) {
      break;
    }
  }
  say_int(n);
  n = 50;
  while (n < 10) {
    say("never");
  }
  var rows: int64 = 0;
  var r: int64 = 0;
  while (r < 4) {
    var c: int64 = 0;
    while (c < r) {
      rows = rows + 1;
      c = c + 1;
    }
    r = r + 1;
  }
  say_int(rows);
  var ch: char = 'a';
  while (ch <= 'e') {
    say_char(ch);
    ch = (char)(ch + 1);
  }
  return n;
}
