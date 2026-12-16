#!/bin/sh
# writes h2.as as a Mettle module, then builds and runs use.mettle and host.mettle against it
set -e
cd "$(dirname "$0")"
assay="${1:-../../build/linux/release/assay}"
out=$(mktemp -d)
"$assay" emit --lib h2.as > "$out/h2.mettle"
cp host.mettle use.mettle "$out/"
(cd "$out" && mettle --build --release --quiet use.mettle -o use)
(cd "$out" && mettle --build --release --quiet host.mettle -o host)
"$out/use"
"$out/host"
rm -rf "$out"
