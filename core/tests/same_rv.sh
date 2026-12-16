#!/bin/sh
# builds a program for riscv64, runs it under qemu, and fails unless it prints what the interpreter prints
assay="$1"
file="$2"
if ! command -v qemu-riscv64 > /dev/null; then
  echo "riscv64: no qemu-riscv64 here, not run"
  exit 0
fi
dir=$(mktemp -d)
"$assay" "$file" > "$dir/run.txt" 2>&1
"$assay" build "$file" -o "$dir/prog" --target riscv64 > "$dir/build.txt" 2>&1 || { cat "$dir/build.txt"; rm -rf "$dir"; exit 1; }
qemu-riscv64 "$dir/prog" > "$dir/built.txt" 2>&1
if ! cmp -s "$dir/run.txt" "$dir/built.txt"; then
  echo "the interpreter and the riscv64 build differ for $file"
  diff "$dir/run.txt" "$dir/built.txt" | head -20
  rm -rf "$dir"
  exit 1
fi
echo "riscv64: same output"
rm -rf "$dir"
