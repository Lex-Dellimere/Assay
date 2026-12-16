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

## When the collector runs

```mermaid
flowchart TD
    A[the program makes a value] --> B{heap bytes above the limit?}
    B -- no --> A
    B -- yes --> H{inside gc.hold?}
    H -- yes --> M{heap bytes above --memory?}
    M -- no --> A
    M -- yes --> C[collect]
    H -- no --> C
    K[gc.collect called] --> C
    C --> P{policy set?}
    P -- no --> D[new limit is twice the bytes kept]
    P -- yes --> E[new limit is f of kept and runs]
    D --> A
    E --> A
```

## stats

```assay
use gc

let start = gc.stats()
let rows = []
for i in 0..100 {
    rows.push([i, i + 1])
}
let now = gc.stats()
print(now["objects"] - start["objects"])
print(now["bytes"] > start["bytes"])
print(now["runs"])
```

```output
101
true
0
```

- `let start = gc.stats()` reads the counters into a map before the work.
- `let rows = []` and the loop make one array for `rows` and one array of two numbers for each
  of the 100 passes, and `rows` holds all of them.
- `let now = gc.stats()` reads the counters again.
- The first `print` writes `101`, the growth of `objects`: 100 small arrays and `rows`.
- The second `print` writes `true`, because the arrays added to `bytes`.
- The third `print` writes `0`. The heap never passed its limit, so no collection has run.

## collect

```assay
use gc

for i in 0..100 {
    let garbage = [i, i + 1, i + 2]
    len(garbage)
}
let before = gc.stats()
gc.collect()
let after = gc.stats()
print(before["objects"], after["objects"])
print(before["runs"], after["runs"])
```

```output
111 6
0 1
```

- The loop makes an array on each of its 100 passes, and none of them can be reached once the
  pass ends. The heap is below its limit, so it keeps them.
- `let before = gc.stats()` reads the counters with those arrays still in the heap.
- `gc.collect()` runs the collector at once, and it frees the arrays.
- `let after = gc.stats()` reads the counters after the run.
- The first `print` writes `111 6`, the objects before and after. The 100 arrays are gone.
- The second `print` writes `0 1`, the runs before and after. The call made one run.

## policy

```assay
use gc

fn churn() -> num {
    var total = 0
    for i in 0..100000 {
        total += len([i, i])
    }
    return total
}

fn roomy(kept: num, runs: num) -> num { kept * 8 + 4000000 }
fn tight(kept: num, runs: num) -> num { kept + 20000 }

fn runs_of(f: fn) -> num {
    let start = gc.stats()["runs"]
    f()
    return gc.stats()["runs"] - start
}

print("default", runs_of(churn))
gc.policy(roomy)
print("roomy", runs_of(churn))
gc.policy(tight)
print("tight", runs_of(churn))
gc.policy(nil)
print("default", runs_of(churn))
```

```output
default 9
roomy 2
tight 207
default 9
```

- `churn` makes 100000 short lived arrays, so the collector has to run to free them.
- `roomy` and `tight` are functions of the top level with two `num` parameters and a `num`
  result, which `gc.policy` needs. `roomy` lets the heap hold eight times what the last run
  kept plus 4000000 bytes. `tight` lets it hold what the last run kept plus 20000 bytes.
  Neither reads `runs`, which a policy may leave unused.
- `runs_of` reads the run count, calls the function it gets and returns the runs it caused.
- The first `print` writes `default 9`. With the rule of doubling, `churn` causes 9 runs.
- `gc.policy(roomy)` sets the rule, and the second `print` writes `roomy 2`. A larger limit
  gives fewer runs.
- `gc.policy(tight)` sets the next rule, and the third `print` writes `tight 207`. A smaller
  limit gives more runs.
- `gc.policy(nil)` gives back the rule of doubling, and the last `print` writes `default 9`.

## hold

```assay
use gc

fn churn() -> num {
    var total = 0
    for i in 0..50000 {
        total += len([i, i])
    }
    return total
}

let start = gc.stats()["runs"]
churn()
let free = gc.stats()["runs"] - start
let inside = gc.hold(fn () {
    let from = gc.stats()["runs"]
    churn()
    gc.stats()["runs"] - from
})
print(free > 0, inside)
```

```output
true 0
```

- `churn` makes 50000 short lived arrays.
- `let start = gc.stats()["runs"]` reads the run count, `churn()` runs with the collector
  free, and `free` is the number of runs it caused.
- `gc.hold(fn () { ... })` calls the function with the collector waiting. Inside it, `from`
  reads the run count, `churn()` makes the same 50000 arrays, and the last line gives the runs
  that happened in between. `gc.hold` returns that number, and `inside` holds it.
- `print(free > 0, inside)` writes `true 0`. The first call to `churn` caused runs, and the
  call inside `gc.hold` caused none.

## region

```assay
use gc

fn packet(n: num) -> num {
    var sum = 0
    for i in 0..n {
        sum += len([i, i])
    }
    return sum
}

gc.collect()
let before = gc.stats()["objects"]
let inside = gc.region(fn () {
    packet(1000)
    gc.stats()["objects"]
})
let after = gc.stats()["objects"]
print(before, inside, after)
```

```output
5 1005 5
```

- `packet` makes 1000 arrays and gives back a sum.
- `gc.collect()` clears the garbage of the start, so the count before the region is exact.
- `let before = gc.stats()["objects"]` reads the objects the heap holds, which is 5.
- `gc.region(fn () { ... })` calls the function. `packet(1000)` makes 1000 arrays, and the
  last line reads the objects while the region is still open. `inside` is that number, 1005.
- When the function returns, the heap frees at once the 1000 arrays the function made, and
  keeps the number it returned.
- `let after = gc.stats()["objects"]` reads the objects again, and it is 5.
- `print(before, inside, after)` writes `5 1005 5`. The heap holds the same 5 objects before
  the region and after it.

A region fails when a value made inside it is still held by something older. This program
gives an array to `seen`, which was made before the region.

```text
use gc

let seen = []
gc.region(fn () {
    seen.push([1, 2, 3])
})
print(len(seen))
```

The run stops at the end of the region and prints this, and the last `print` never runs.

```text
broken_region.as:4:10: error: an array made in gc.region is still held after the region ends
   │
 4 │ gc.region(fn () {
   │          ^
  in top level (broken_region.as:4)
```

## static

A `static` that calls one of these functions does not load.

```text
broken_static.as:3:8: error: the static n reaches the world with stats, and a static touches nothing
   │
 3 │ static n = gc.stats()
   │        ^
```
