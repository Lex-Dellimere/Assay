fn test(p: Pair*) -> int64 {
  var w: uint32 = 4294967293;
  say_int((int64)(7 / w));
  say_int((int64)(7 % w));
  say_bool(7 < w);
  say_int((int64)(w / -7));
  say_bool(w > -1);
  var h: uint16 = 65000;
  var s: int8 = -1;
  say_int((int64)(h / s));
  say_bool(h < s);
  var b: uint8 = 200;
  say_int((int64)(-100 / b));
  var big: uint64 = 18446744073709551615;
  say_int((int64)(big / 3));
  say_int((int64)(7 / big));
  var five: uint32 = 5;
  say_bool(-1 < five);
  say_bool(five > -1);
  say_bool(7 < five);
  say_bool(five < 7);
  say_bool(b < 300);
  say_bool(300 > b);
  say_bool(-1 == five);
  say_bool(-1 < big);
  if (-1 < five) {
    say("never");
  }
  if (five > 3) {
    say("five is above 3");
  }
  return 0;
}
