fn sum(xs: uint8[]) -> int64 {
  var t: int64 = 0;
  for i in 0..xs.length {
    t = t + (int64)xs[i];
  }
  return t;
}

fn test(p: Pair*) -> int64 {
  var d: uint8[] = p.data;
  say_int(d.length);
  say_int(sum(d));
  d[0] = d[0] + 10;
  say_int((int64)p.data[0]);
  say_int(double_sum(p.data));
  var w: uint8 = d[3];
  d[3] = 255;
  d[3] = d[3] + 1;
  say_int((int64)d[3]);
  d[3] = w;
  return sum(p.data);
}
