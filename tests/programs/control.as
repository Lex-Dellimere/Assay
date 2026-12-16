fn fib(n: int64) -> int64 {
  if (n < 2) {
    return n;
  }
  return fib(n - 1) + fib(n - 2);
}

fn is_even(n: int64) -> bool {
  if (n == 0) {
    return true;
  }
  return is_odd(n - 1);
}

fn is_odd(n: int64) -> bool {
  if (n == 0) {
    return false;
  }
  return is_even(n - 1);
}

fn grade(n: int64) -> string {
  if (n >= 90) {
    return "high";
  } else if (n >= 50) {
    return "middle";
  } else {
    return "low";
  }
}

fn test(p: Pair*) -> int64 {
  say_int(fib(20));
  say_bool(is_even(10));
  say_bool(is_odd(7));
  say(grade(95));
  say(grade(50));
  say(grade(3));
  var total: int64 = 0;
  for i in 0..10 {
    if (i == 3) {
      continue;
    }
    if (i == 8) {
      break;
    }
    total = total + i;
  }
  say_int(total);
  var n: int64 = 0;
  var steps: int64 = 0;
  while (n < 100) {
    n = n * 2 + 1;
    steps = steps + 1;
  }
  say_int(steps);
  var hits: int64 = 0;
  for i in 0..5 {
    for j in 0..5 {
      if (j > i) {
        break;
      }
      hits = hits + 1;
    }
  }
  say_int(hits);
  var k: int32 = 3;
  for i in k..k + 3 {
    say_int((int64)i);
  }
  for i in 5..2 {
    say("never");
  }
  {
    var inner: int64 = 4;
    say_int(inner);
  }
  return total;
}
