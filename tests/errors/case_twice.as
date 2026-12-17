fn test(p: Pair*) -> int64 {
  switch (p.b) {
    case 1, 2: { say("low"); }
    case 2..4: { say("mid"); }
  }
  return 0;
}
