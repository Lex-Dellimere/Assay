fn noisy(tag: string, v: bool) -> bool {
  say(tag);
  return v;
}

fn test(p: Pair*) -> int64 {
  say_bool(noisy("a", false) && noisy("b", true));
  say_bool(noisy("c", true) || noisy("d", true));
  say_bool(noisy("e", true) && noisy("f", false) || noisy("g", true));
  say_bool(!(1 < 2));
  var x: int64 = -1;
  var y: uint64 = 1;
  var z: uint64 = 0xffffffffffffffff;
  say_bool(x < 0);
  say_bool(z > y);
  say_bool(z >= y && y <= z);
  say_bool(z > 5);
  if (z > 5) {
    say("z is large");
  }
  var neg: int64 = -7;
  if (neg < 3 && neg >= -7 && neg != -6) {
    say("neg in range");
  }
  var a: int32 = 5;
  var b: int32 = 5;
  say_bool(a == b);
  say_bool(a != b);
  say_bool(a >= b && a <= b && !(a > b) && !(a < b));
  var t: bool = a > 3;
  if (t) {
    say("t");
  }
  if (!t || a == 4) {
    say("never");
  }
  var both: bool = t && b == 5;
  say_bool(both);
  if (p.flag && p.a == 1) {
    say("flag");
  }
  return 1;
}
