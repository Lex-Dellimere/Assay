`spawn runs a call in a task with its own copy of the definitions, and wait gives its result`

def square = fun (n: int): int -> n * n;
def first = spawn square(7);
assert(type(first) == "task", "Expected a task value");
assert(first.wait() == 49, "Expected the result of the call");
assert(first.wait() == 49, "Expected the same result from a second wait");
assert(first.done(), "Expected done after a wait");
assert(first == first && first != spawn square(1), "Expected a task to equal only itself");
assert(fmt("?", first) == "task", "Expected the text of a task");

`many tasks`
def many = [];
for (i in 0..300) { many.push(spawn square(i)); }
var sum = 0;
for (i, t in many) {
    assert(t.wait() == i * i, "Expected each task to give its own result");
    sum += t.wait();
}
assert(sum == 8955050, "Expected the sum of 300 squares");

`ten thousand tasks`
def crowd = [];
for (i in 0..10000) { crowd.push(spawn square(i % 100)); }
var crowd_sum = 0;
for (t in crowd) { crowd_sum += t.wait(); }
assert(crowd_sum == 32835000, "Expected ten thousand results");

`a parallel sum equals the serial one`
def weigh = fun (from: int, to: int): int -> {
    var acc = 0;
    for (i in from..to) { acc += (i * 7 + 3) % 11; }
    ret acc;
};
def parts = [];
for (k in 0..8) { parts.push(spawn weigh(k * 25000, (k + 1) * 25000)); }
var parallel = 0;
for (t in parts) { parallel += t.wait(); }
assert(parallel == weigh(0, 200000), "Expected the parallel sum to equal the serial sum");

`arguments and results are copied deep`
def grow = fun (list, dict) -> {
    list.push(4);
    list[0].push("in");
    dict["more"] = [list, nil, true, 2.5, "text"];
    ret [list, dict];
};
def nested = [[1], 2, 3];
def lookup = ["a": ["b": [1, 2]]];
def grown = (spawn grow(nested, lookup)).wait();
assert(#nested == 3 && #nested[0] == 1, "Expected the caller's array to stay as it was");
assert(#lookup == 1, "Expected the caller's map to stay as it was");
assert(#grown[0] == 4 && grown[0][0][1] == "in", "Expected the task's array back");
assert(grown[1]["a"]["b"][1] == 2, "Expected the nested map back");
assert(grown[1]["more"][0][3] == 4 && ?grown[1]["more"][1], "Expected deep data back");
assert(grown[1]["more"][4] == "text" && grown[1]["more"][3] == 2.5, "Expected each kind back");
grown[0].push(5);
assert(#(spawn grow([[0]], [:])).wait()[0] == 2, "Expected a fresh copy for each task");

def echo = fun (v) -> v;
assert(?(spawn echo(nil)).wait(), "Expected nil to cross");
assert((spawn echo("")).wait() == "" && (spawn echo(-0.5)).wait() == -0.5, "Expected values");
assert(#(spawn echo([])).wait() == 0 && #(spawn echo([:])).wait() == 0, "Expected empty ones");

`a failure in a task is raised by wait and caught by try`
def refuse = fun (n: int): int -> error("no " + str(n), ["code": n]);
def refused = spawn refuse(3);
def caught = try refused.wait() catch (e) e;
assert(caught.message == "no 3" && caught.data["code"] == 3, "Expected the message and data");
assert(caught.trace[0].starts("in refuse"), "Expected the trace of the task first");
assert(caught.trace[#caught.trace - 1].starts("in top level"), "Expected the caller's trace");
assert((try refused.wait() catch (e) e.message) == "no 3", "Expected the failure again");

`a task sees the definitions of the program`
def base = 100;
def table = ["x": 1];
def helper = fun (n) -> n + base + table["x"];
def uses = fun (n: int): int -> helper(n) + #many;
assert((spawn uses(1)).wait() == 102, "Expected definitions with their first values");

def math = import "math";
def shapes = import "../modules/shapes";
def with_modules = fun (w: int) -> shapes.square(w) + math.floor(2.5);
assert((spawn with_modules(3)).wait() == 11, "Expected modules inside a task");

`a definition that spawns or waits has no value in a task, and the rest still run`
def late = first.wait() + 1;
def plain = fun (n: int): int -> n + base;
assert(late == 50 && (spawn plain(1)).wait() == 101, "Expected a task beside such definitions");

`a task can spawn tasks and pass task values on`
def fib = fun (n: int): int -> cond { n < 2: n, else: fib(n - 1) + fib(n - 2) };
def split = fun (n: int): int -> {
    cond { n < 12: { ret fib(n); } }
    def left = spawn split(n - 1), right = spawn split(n - 2);
    ret left.wait() + right.wait();
};
assert((spawn split(20)).wait() == 6765, "Expected tasks that wait for tasks");
def await = fun (t) -> t.wait() + 1;
assert((spawn await(spawn square(4))).wait() == 17, "Expected a task value to cross");

`the array functions that take a function work in a task`
def ordered = fun (xs) -> xs.sort(fun (a, b) -> a < b).map(fun (x) -> x * 2);
assert((spawn ordered([3, 1, 2])).wait()[2] == 6, "Expected array functions inside a task");

`done says whether a task has ended, without waiting`
def gate = channel();
def held = fun (door) -> door.receive();
def waiting = spawn held(gate);
assert(!waiting.done(), "Expected a task that waits to be unfinished");
gate.send(5);
assert(waiting.wait() == 5 && waiting.done(), "Expected the task to end after the send");
