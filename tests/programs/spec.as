fn test(p: Pair*) -> int64 {
  var n: int32 = 42;
  var m: int32 = -7;
  var s: string = "ab";
  var b: bool = true;
  var c: char = 'z';
  var low: int8 = -128;
  var u: uint64 = 18446744073709551615;
  var by: uint8 = 255;
  say("[{n:5}] [{n:<5}] [{n:^5}] [{n:^6}] [{n:05}] [{m:05}] [{m:x}] [{n:X}] [{n:b}] [{n:o}]");
  say("[{s:5}] [{s:>5}] [{s:^5}] [{s:*^6}] [{s:-<4}] [{b:6}] [{c:3}] [{b:>6}]");
  say("[{low:x}] [{u:x}] [{by:08b}] [{n:#>6}] [{m:08x}] [{n:1}] [{n:0}] [{u:X}]");
  say("[{n:*<05}] [{s:05}] [{p.c:>4}] [{p.name:>8}] [{n * 2:x}] [{p.a + 1:03}]");
  return 0;
}
