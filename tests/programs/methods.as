fn test(p: Pair*) -> int64 {
  say_int(p.sum());
  say_int(p->sum());
  p.inner.scale(3);
  say_int((int64)p.inner.x);
  var q: Pair* = p.next;
  q.inner.scale(5);
  say("sum {p.sum()} next {q->sum()}");
  var letters: int32 = 0;
  for ch in p.name {
    if (ch == 'a' || ch == 'i') {
      letters++;
    }
  }
  var bytes: int64 = 0;
  for b in p.data {
    if (b == 3) {
      continue;
    }
    bytes += (int64)b;
  }
  for ch in "skip" {
    if (ch == 'i') {
      break;
    }
    say_char(ch);
  }
  say("{letters} {bytes}");
  return p.sum();
}
