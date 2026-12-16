fn test(p: Pair*) -> int64 {
  var q: Pair* = p.next.next;
  return q.a;
}
