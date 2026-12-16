#!/bin/sh
# runs a program in the interpreter and as a built binary, and fails unless both print the same
assay="$1"
file="$2"
dir=$(mktemp -d)
"$assay" "$file" > "$dir/run.txt" 2>&1
ran=$?
"$assay" build "$file" -o "$dir/prog" > "$dir/build.txt" 2>&1 || { cat "$dir/build.txt"; rm -rf "$dir"; exit 1; }
if mettle --build --release --quiet "$dir/prog.mettle" -o "$dir/again" 2>&1 | grep -q "warning"; then
  echo "mettle warns about the code written for $file"
  rm -rf "$dir"
  exit 1
fi
"$dir/prog" > "$dir/built.txt" 2>&1
built=$?
if [ "$ran" != "$built" ] || ! cmp -s "$dir/run.txt" "$dir/built.txt"; then
  echo "the interpreter and the build differ for $file"
  diff "$dir/run.txt" "$dir/built.txt" | head -20
  rm -rf "$dir"
  exit 1
fi
echo "same output, status $ran"
rm -rf "$dir"
