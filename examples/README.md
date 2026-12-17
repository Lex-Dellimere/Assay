# Examples

- [patch](patch/host.mettle) prices orders with an open function and takes three updates while it
  runs: one that loads, one that does not compile, and one that fails on an empty order. The host
  and its scripts share the method `o.subtotal()`.
- [config](config/host.mettle) reads settings from a script once and checks them into declared
  types before use.
- [filter](filter/host.mettle) lets a script pass or drop packets. `sh filter/run.sh count` runs it
  as a script, on riscv32, built in as Mettle and with no script, and counts instructions.
- [live](live/host.mettle) reloads its control script whenever the file changes. `sh live/run.sh`
  swaps the file between ticks, and `sh live/run.sh riscv32` does the same under qemu.

`mbuild build` builds `patch`, `config` and `router` into `build/linux/debug`.
