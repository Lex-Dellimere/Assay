#!/bin/sh
# builds each test script as plain Mettle and checks it prints its golden output
root=$(cd "$(dirname "$0")/.." && pwd)
mettle=$(command -v mettle || echo "$HOME/.local/bin/mettle")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/lib"
ln -s "$root/src" "$work/lib/assay"
for script in "$@"; do
  name=$(basename "$script" .as)
  cat "$root/tests/host/prelude.mettle" "$script" > "$work/$name.mettle"
  if ! "$mettle" --build "$work/$name.mettle" -I "$work/lib" -I "$root/tests/host" \
    -o "$work/$name" > "$work/$name.log" 2>&1; then
    cat "$work/$name.log"
    echo "$name: Mettle refused it"
    exit 1
  fi
  "$work/$name" > "$work/$name.out"
  if ! cmp -s "$work/$name.out" "$root/tests/golden/program_$name/stdout"; then
    diff "$work/$name.out" "$root/tests/golden/program_$name/stdout" | head -20
    echo "$name: Assay and Mettle differ"
    exit 1
  fi
  echo "$name: same"
done
