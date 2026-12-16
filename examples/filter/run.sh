#!/bin/sh
# builds the router three ways for this machine and for riscv32, runs each and counts instructions
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/lib"
ln -s "$root/src" "$work/lib/assay"
cat "$here/native.mettle" "$here/filter.as" > "$work/native.mettle"
cp "$here/packets.mettle" "$work/"
mettle --build --release "$here/host.mettle" -I "$work/lib" -o "$work/router" > /dev/null
mettle --build --release "$work/native.mettle" -o "$work/native" > /dev/null
mettle --build --release "$here/host.mettle" -I "$work/lib" --target riscv32-linux \
  -o "$work/router32" > /dev/null
count() {
  valgrind --tool=callgrind --callgrind-out-file=/dev/null "$@" 2>&1 >/dev/null \
    | sed -n 's/.*Collected : //p'
}
echo "script:      $("$work/router")"
echo "riscv32:     $(qemu-riscv32 "$work/router32")"
echo "built in:    $("$work/native")"
echo "no script:   $("$work/router" plain)"
if [ "$1" = "count" ]; then
  echo "instructions with the script:   $(count "$work/router")"
  echo "instructions built in:          $(count "$work/native")"
  echo "instructions with no script:    $(count "$work/router" plain)"
fi
