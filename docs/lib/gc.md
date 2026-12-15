# gc

`use gc`

The collector frees the records, arrays, maps, strings and functions that no name can reach.
It runs when the heap passes a limit, and after a run the limit becomes twice what it kept.
These functions read it, run it and change that rule.

- `gc.stats()` returns a map with `bytes`, the bytes the heap holds, `objects` and `cells`,
  the records and arrays and the other values it holds, and `runs`, the collections so far.
- `gc.collect()` runs the collector now.
- `gc.policy(f)` gives the rule for the limit to a function of two numbers that gives a number.
  After each collection the collector calls `f(kept, runs)` with the bytes it kept and the
  collections so far, and the heap may hold the bytes `f` gives before the next one runs. `f`
  must be a function of the top level whose parameters are `num` or `int` and whose body only
  computes with numbers, which the loader turns into machine code, so the collector calls it
  without the interpreter. Any other function fails with the data `"policy"`, and on a
  machine with no native code every function does. A limit of 0 runs the collector at every
  chance, and a very large limit lets it wait until `--memory` is reached.
  `gc.policy(nil)` gives back the rule of doubling.
- `gc.hold(f)` calls `f()` with the collector waiting, and gives its result. The collector
  still runs when the heap would pass `--memory`. Use it around a stretch of work that must
  not pause.
- `gc.region(f)` calls `f()` and gives its result. When `f` returns, the heap frees at once
  everything `f` made except its result, so work done per packet or per request leaves the
  heap as it found it. If a value that `f` made is still held by anything older, such as an
  array made before the call, the run stops: `an array made in gc.region is still held after
  the region ends`. A failure in `f` passes through, and the heap keeps what the failure holds.

These functions reach outside the definitions of the program, so a `static` or a `lazy`
cannot call them, and the check pass sets aside a function that does.

## Example

```assay
use gc

fn roomy(kept: num, runs: num) -> num { kept * 4 + 1000000 }

gc.policy(roomy)
let sum = gc.hold(fn () {
    var total = 0
    for i in 0..1000 { total += len([i, i]) }
    total
})
print(sum, gc.stats()["runs"] >= 0)
```
