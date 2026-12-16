const greeting: string = "hi\tthere\n";

fn count(s: string, c: char) -> int64 {
  var n: int64 = 0;
  for i in 0..s.length {
    if (s[i] == c) {
      n = n + 1;
    }
  }
  return n;
}

fn test(p: Pair*) -> int64 {
  say(greeting);
  say("braces {{ and }} stay");
  say("quote \" and backslash \\");
  var s: string = "banana";
  say_int(s.length);
  say_int(count(s, 'a'));
  say_char(s[0]);
  say_bool(s == "banana");
  say_bool(s != "bandana");
  say_bool(s == name(1));
  say(name(1));
  say(name(2));
  say(p.name);
  var old: string = p.name;
  p.name = "renamed";
  say(old);
  say(p.name);
  p.name = old;
  say_int(p.name.length);
  var e: string = "";
  say_int(e.length);
  return count(greeting, 't');
}
