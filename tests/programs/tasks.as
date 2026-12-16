# spawn runs a call in a task with its own copy of the definitions, and wait gives its result
use math
use mods.shapes

fn square(n: int) -> int { n * n }
let first = spawn square(7)
assert(type(first) == "task", "Expected a task value")
assert(first.wait() == 49, "Expected the result of the call")
assert(first.wait() == 49, "Expected the same result from a second wait")
assert(first.done(), "Expected done after a wait")
assert(first == first and first != spawn square(1), "Expected a task to equal only itself")
assert(str(first) == "task", "Expected the text of a task")

# many tasks
let many = []
for i in 0..300 { many.push(spawn square(i)) }
var sum = 0
for i, t in many {
    assert(t.wait() == i * i, "Expected each task to give its own result")
    sum += t.wait()
}
assert(sum == 8955050, "Expected the sum of 300 squares")

# ten thousand tasks
let crowd = []
for i in 0..10000 { crowd.push(spawn square(i % 100)) }
var crowd_sum = 0
for t in crowd { crowd_sum += t.wait() }
assert(crowd_sum == 32835000, "Expected ten thousand results")

# a parallel sum equals the serial one
fn weigh(from: int, to: int) -> int {
    var acc = 0
    for i in from..to { acc += (i * 7 + 3) % 11 }
    return acc
}
let parts = []
for k in 0..8 { parts.push(spawn weigh(k * 25000, (k + 1) * 25000)) }
var parallel = 0
for t in parts { parallel += t.wait() }
assert(parallel == weigh(0, 200000), "Expected the parallel sum to equal the serial sum")

# arguments and results are copied deep
fn grow(list: array, dict: map) -> array
    where len(list) > 0 and type(list[0]) == "array"
{
    list.push(4)
    list[0].push("in")
    dict["more"] = [list, nil, true, 2.5, "text"]
    return [list, dict]
}
let nested = [[1], 2, 3]
let lookup = ["a": ["b": [1, 2]]]
let grown = spawn grow(nested, lookup).wait()
assert(len(nested) == 3 and len(nested[0]) == 1, "Expected the caller's array to stay as it was")
assert(len(lookup) == 1, "Expected the caller's map to stay as it was")
assert(len(grown[0]) == 4 and grown[0][0][1] == "in", "Expected the task's array back")
assert(grown[1]["a"]["b"][1] == 2, "Expected the nested map back")
assert(grown[1]["more"][0][3] == 4 and grown[1]["more"][1] == nil, "Expected deep data back")
assert(grown[1]["more"][4] == "text" and grown[1]["more"][3] == 2.5, "Expected each kind back")
grown[0].push(5)
assert(len(spawn grow([[0]], [:]).wait()[0]) == 2, "Expected a fresh copy for each task")

fn echo(v: any) -> any { v }
assert(spawn echo(nil).wait() == nil, "Expected nil to cross")
assert(spawn echo("").wait() == "" and spawn echo(-0.5).wait() == -0.5, "Expected values")
assert(
    len(spawn echo([]).wait()) == 0 and len(spawn echo([:]).wait()) == 0,
    "Expected empty ones"
)

# a failure in a task is raised by wait and caught by try
fn refuse(n: int) -> int { error("no " + str(n), ["code": n]) }
let refused = spawn refuse(3)
let caught = try refused.wait() catch e { e }
assert(caught.message == "no 3" and caught.data["code"] == 3, "Expected the message and data")
assert(caught.trace[0].starts("in refuse"), "Expected the trace of the task first")
assert(caught.trace[len(caught.trace) - 1].starts("in top level"), "Expected the caller's trace")
assert(try refused.wait() catch e { e.message } == "no 3", "Expected the failure again")

# a task sees the definitions of the program
let base = 100
let table = ["x": 1]
fn helper(n: num) -> num { n + base + table["x"] }
fn uses(n: int) -> int { helper(n) + len(many) }
assert(spawn uses(1).wait() == 102, "Expected definitions with their first values")

fn with_modules(w: int) -> num { shapes.square(w) + math.floor(2.5) }
assert(spawn with_modules(3).wait() == 11, "Expected modules inside a task")

# a definition that spawns or waits has no value in a task, and the rest still run
let late = first.wait() + 1
fn plain(n: int) -> int { n + base }
assert(late == 50 and spawn plain(1).wait() == 101, "Expected a task beside such definitions")

# a task can spawn tasks and pass task values on
fn fib(n: int) -> int { when { n < 2 -> n, else -> fib(n - 1) + fib(n - 2) } }
fn split(n: int) -> int {
    when { n < 12 -> { return fib(n) } }
    let left = spawn split(n - 1), right = spawn split(n - 2)
    return left.wait() + right.wait()
}
assert(spawn split(20).wait() == 6765, "Expected tasks that wait for tasks")
fn await(t: any) -> num where type(t) == "task" { t.wait() + 1 }
assert(spawn await(spawn square(4)).wait() == 17, "Expected a task value to cross")

# the array functions that take a function work in a task
fn ordered(xs: [num]) -> array { xs.sort(fn (a, b) { a < b }).map(fn (x) { x * 2 }) }
assert(spawn ordered([3, 1, 2]).wait()[2] == 6, "Expected array functions inside a task")

# done says whether a task has ended, without waiting
let gate = channel()
fn held(door: any) -> any where type(door) == "channel" { door.receive() }
let waiting = spawn held(gate)
assert(not waiting.done(), "Expected a task that waits to be unfinished")
gate.send(5)
assert(waiting.wait() == 5 and waiting.done(), "Expected the task to end after the send")

type parcel = { id: int, tags: [str], inner: parcel? }

fn open_parcel(p: parcel) -> str { "{p.id} {len(p.tags)} {(p.inner ?? p).id}" }
let sent = parcel { id: 1, tags: ["a"], inner: parcel { id: 2, tags: [], inner: nil } }
assert(spawn open_parcel(sent).wait() == "1 1 2", "Expected a record to cross into a task")

fn doubled(n: int) -> any {
    var x = [1]
    for i in 0..n { x = [x, x] }
    return x
}
let wide = doubled(30)
let pipe = channel(1)
pipe.send(wide)
let back = pipe.receive()
assert(back == wide, "Expected a value with shared parts to arrive whole")
back[0].push(2)
assert(len(back[1]) == 3, "Expected the shared parts to stay shared")
