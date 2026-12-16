#!/bin/sh
# counts the instructions of 10,240,000 frame header reads by hand and from h2.as
set -e
cd "$(dirname "$0")"
assay="${1:-../../build/linux/release/assay}"
out=$(mktemp -d)
"$assay" emit --lib h2.as > "$out/h2.mettle"
python3 - "$out" <<'PY'
import sys
out = sys.argv[1]
common = open('bench_common.txt').read()
for name in ('bench_hand', 'bench_assay'):
    text = open(name + '.mettle').read().replace('COMMON', common)
    open(out + '/' + name + '.mettle', 'w').write(text)
PY
for name in bench_hand bench_assay; do
  (cd "$out" && mettle --build --release --quiet $name.mettle -o $name)
  count=$(valgrind --tool=cachegrind --cache-sim=no --cachegrind-out-file=/dev/null "$out/$name" 2>&1 | grep "I refs" | sed 's/.*I refs: *//')
  echo "$name: $count instructions, result $("$out/$name")"
done
rm -rf "$out"
