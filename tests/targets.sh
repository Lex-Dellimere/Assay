#!/bin/sh
# builds the runner for riscv64 and riscv32 and checks every test prints its golden output
root=$(cd "$(dirname "$0")/.." && pwd)
mettle=$(command -v mettle || echo "$HOME/.local/bin/mettle")
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/lib"
ln -s "$root/src" "$work/lib/assay"
status=0
for arch in riscv64 riscv32; do
  if ! "$mettle" --build --release "$root/tests/host/runner.mettle" -I "$work/lib" \
    --target "$arch-linux" -o "$work/runner_$arch" > "$work/$arch.log" 2>&1; then
    cat "$work/$arch.log"
    exit 1
  fi
  for dir in programs fail errors; do
    for script in "$root"/tests/$dir/*.as; do
      name=$(basename "$script" .as)
      case $dir in
        programs) golden=program_$name ;;
        fail) golden=fail_$name ;;
        errors) golden=error_$name ;;
      esac
      cd "$root"
      "qemu-$arch" "$work/runner_$arch" "tests/$dir/$name.as" > "$work/out" 2>&1
      if ! cmp -s "$work/out" "$root/tests/golden/$golden/stdout"; then
        echo "$arch $golden differs"
        status=1
      fi
    done
  done
  echo "$arch: done"
done
exit $status
