var calls: int64 = 0;
var last: string = "none";
const step: int64 = 10;
var flag: bool;

fn bump() -> int64 {
  calls = calls + step;
  return calls;
}

fn test(p: Pair*) -> int64 {
  say(last);
  last = "set";
  say_bool(flag);
  flag = true;
  bump();
  return bump();
}
