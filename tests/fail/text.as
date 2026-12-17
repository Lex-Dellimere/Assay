fn test(p: Pair*) -> int64 {
  var s: string = "xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx";
  var n: int64 = 0;
  for i in 0..10 {
    n = n + size("{s}{s}{s} {i}");
  }
  say("{n} so far");
  return size("{s}{s}{s}{s}");
}
