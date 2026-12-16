#!/bin/sh
# builds the three programs and prints the best of nine runs of each and its instruction count
set -e
cd "$(dirname "$0")"
assay="${1:-../build/linux/release/assay}"
out=$(mktemp -d)
"$assay" emit --lib ipv4.as > "$out/gen.mettle"
python3 - "$out" <<'PY'
import sys
out = sys.argv[1]
harness = open('harness.txt').read()
for name in ('main_assay', 'main_hand'):
    text = open(name + '.mettle').read().replace('HARNESS', harness)
    open(out + '/' + name + '.mettle', 'w').write(text)
PY
(cd "$out" && mettle --build --release --quiet main_assay.mettle -o assay_bin)
(cd "$out" && mettle --build --release --quiet main_hand.mettle -o hand_bin)
gcc -O2 -o "$out/c_bin" hand.c
best() {
  python3 - "$1" "$2" <<'PY'
import subprocess, sys, time
low = None
for _ in range(9):
    start = time.perf_counter()
    result = subprocess.run([sys.argv[1]], capture_output=True, text=True).stdout.strip()
    spent = time.perf_counter() - start
    low = spent if low is None or spent < low else low
count = ""
try:
    grind = ["valgrind", "--tool=cachegrind", "--cache-sim=no", "--cachegrind-out-file=/dev/null"]
    text = subprocess.run(grind + [sys.argv[1]], capture_output=True, text=True).stderr
    for line in text.splitlines():
        if "I refs:" in line:
            count = ", " + line.split("I refs:")[1].strip() + " instructions"
except OSError:
    pass
print(f"{sys.argv[2]}: {low:.3f} s{count}, result {result}")
PY
}
best "$out/assay_bin" "assay through mettle"
best "$out/hand_bin" "mettle by hand"
best "$out/c_bin" "c with gcc -O2"
rm -rf "$out"
