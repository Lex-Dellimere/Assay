fn twice(n: int64) -> int64 {
  return n * 2;
}

fn test(p: Pair*) -> int64 {
  say("a {p.a} b {p.b} c {p.c} d {p.d} e {p.e} f {p.f}");
  say("g {p.g} h {p.h} flag {p.flag} ch {p.ch} name {p.name}");
  var low: int64 = -9223372036854775807 - 1;
  var top: uint64 = 18446744073709551615;
  var small: int8 = -128;
  say("{low} {top} {small} {small + 1} {0} {-7} {4000000000}");
  say("{{ } }} \"quoted\" tab\tend");
  say("{name(1)} and {name(2)} and {twice(21)}");
  say("{p.next.name} {p.inner.x + p.inner.y} {(int64)p.c * 2} {p.a == 1}");
  say("size {size("abc {p.a} xyz")} after");
  var total: int64 = 0;
  for i in 0..100000 {
    total = total + size("item {i}");
  }
  say_int(total);
  say("{p.name}");
  say("{p.c}{p.ch}{p.flag}");
  return size("{p.name}!");
}
