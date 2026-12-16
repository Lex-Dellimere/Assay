fn down(n: int64) -> int64 {
  return down(n + 1) + 1;
}
fn test(p: Pair*) -> int64 {
  return down(0);
}
