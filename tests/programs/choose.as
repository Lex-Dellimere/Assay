fn sign(n: int64) -> int32 {
  return if (n < 0) { -1 } else if (n == 0) { 0 } else { 1 };
}

fn bigger(a: int64, b: int64) -> int64 {
  return if (a > b) a else b;
}

fn kind(code: int32) -> string {
  return switch (code) {
    case 1: "one",
    case 2, 3: "two or three",
    case 10..12: "ten to twelve",
    case -5..-1: "below zero",
    default: "other",
  };
}

fn letter(c: char) -> int32 {
  return switch (c) {
    case 'a', 'e', 'i', 'o', 'u': 1,
    case 'p'..'t': 2,
    default: 0,
  };
}

fn wide(u: uint64) -> int32 {
  return switch (u) {
    case 0: 0,
    case 18446744073709551615: 2,
    case 9223372036854775808..18446744073709551614: 1,
    default: 3,
  };
}

fn test(p: Pair*) -> int64 {
  say_int((int64)sign(-4));
  say_int((int64)sign(0));
  say_int((int64)sign(9));
  say_int(bigger(3, 8));
  var small: uint8 = if (p.flag) { 200 } else { 0 };
  say_int((int64)small);
  var mixed = if (p.a > 0) { 7 } else { 3000000000 };
  say_int(mixed);
  var x: int32 = 5;
  var y: int32 = if (x > 3) { x * 2 } else { 1 };
  say_int((int64)y);
  say(if (p.flag) { "yes" } else { "no" });
  say_bool(if (x == 5) { p.flag } else { false });
  say("{if (x > 1) { "many" } else { "one" }} and {kind(11)}");
  for i in -6..14 {
    say("{i} {kind(i)}");
  }
  say_int((int64)(letter('a') * 100 + letter('q') * 10 + letter('!')));
  var top: uint64 = 18446744073709551615;
  var mid: uint64 = 9223372036854775809;
  say_int((int64)(wide(0) * 1000 + wide(top) * 100 + wide(mid) * 10 + wide(5)));
  var hits: int32 = 0;
  for i in 0..6 {
    switch (i) {
      case 1: { continue; }
      case 2: { break; }
      case 3:
      case 4: { hits = hits + 10; }
      default: { hits = hits + 1; }
    }
    hits = hits + 100;
  }
  say_int((int64)hits);
  var n: int32 = 0;
  while (n < 4) {
    switch (n) {
      case 0: { say("zero"); }
      case 2: {
        switch (p.c) {
          case 200: { say("inner 200"); }
          default: { say("inner other"); }
        }
      }
    }
    n = n + 1;
  }
  switch (p.ch) {
    case 'q': { say("q"); }
    default: { say("not q"); }
  }
  return (int64)hits;
}
