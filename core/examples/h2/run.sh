#!/bin/sh
# writes h2.as as a Mettle module, builds host.mettle against it and runs the result
set -e
cd "$(dirname "$0")"
assay="${1:-../../build/linux/release/assay}"
out=$(mktemp -d)
"$assay" emit --lib h2.as > "$out/h2.mettle"
cp host.mettle "$out/host.mettle"
(cd "$out" && mettle --build --release --quiet host.mettle -o host)
"$out/host"
rm -rf "$out"
