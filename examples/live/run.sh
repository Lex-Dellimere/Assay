#!/bin/sh
# runs the thermostat and swaps its script between ticks; give riscv64 or riscv32 to run it there
here=$(cd "$(dirname "$0")" && pwd)
root=$(cd "$here/../.." && pwd)
mettle=$(command -v mettle || echo "$HOME/.local/bin/mettle")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/lib"
ln -s "$root/src" "$work/lib/assay"
if [ -n "$1" ]; then
  "$mettle" --build "$here/host.mettle" -I "$work/lib" --target "$1-linux" -o "$work/live" \
    > /dev/null || exit 1
  run="qemu-$1 $work/live"
else
  "$mettle" --build "$here/host.mettle" -I "$work/lib" -o "$work/live" > /dev/null || exit 1
  run="$work/live"
fi
cp "$here/plain.as" "$work/room.as"
mkfifo "$work/ticks"
$run "$work/room.as" < "$work/ticks" > "$work/out" &
exec 3> "$work/ticks"
done=0
tick() {
  echo tick >&3
  done=$((done + 1))
  while [ "$(grep -c '^tick' "$work/out")" -lt "$done" ]; do
    sleep 0.02
  done
}
tick
tick
tick
cp "$here/band.as" "$work/room.as"
tick
tick
tick
tick
cp "$here/typo.as" "$work/room.as"
tick
tick
cp "$here/stuck.as" "$work/room.as"
tick
tick
cp "$here/band.as" "$work/room.as"
tick
exec 3>&-
wait
cat "$work/out"
