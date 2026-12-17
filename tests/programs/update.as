fn test(p: Pair*) -> int64 {
  var i: int8 = 127;
  i++;
  var u: uint8 = 0;
  u--;
  var x: int32 = 10;
  x += 5;
  x -= 2;
  x *= 3;
  x /= 4;
  x %= 5;
  x <<= 3;
  x >>= 1;
  x |= 1;
  x &= 7;
  x ^= 2;
  var w: uint32 = 3;
  w -= 5;
  say("{i} {u} {x} {w}");
  var before: int64 = p.a;
  p.a += 1;
  p.inner.y *= 2;
  p.data[1] += 254;
  say("{p.a - before} {p.inner.y} {p.data[1]}");
  var n: int64 = 0;
  var count: int32 = 0;
  while (n < 1000) {
    n += 7;
    count++;
  }
  say("{n} {count}");
  return (int64)count;
}
