`closures capture variables, and each call of a function makes its own variables`

def counter = fun () -> {
    var n = 0;
    def next = fun () -> {
        n = n + 1;
        ret n;
    };
    ret next;
};

def a = counter(), b = counter();
a();
a();
assert(a() == 3, "Expected a counter to reach 3");
assert(b() == 1, "Expected counters to be independent");

var total = 0;
def add = fun (x) -> {
    total = total + x;
    ret total;
};
add(5);
assert(add(7) == 12, "Expected the captured variable to accumulate");
assert(total == 12, "Expected the outer variable to change");

def twice = fun (f) -> {
    def apply = fun (x) -> f(f(x));
    ret apply;
};
def inc = fun (x) -> x + 1;
def inc2 = twice(inc);
assert(inc2(5) == 7, "Expected nested closures to compose");

def make_pair = fun () -> {
    var v = 0;
    def set = fun (x) -> { v = x; };
    def get = fun () -> v;
    ret [set, get];
};
def pair = make_pair();
def setter = pair[0], getter = pair[1];
setter(9);
assert(getter() == 9, "Expected two closures to share one variable");

def keep = fun (v) -> {
    def get = fun () -> v;
    ret get;
};
var fs = [nil, nil, nil], i = 0;
loop (nil; i < 3; i += 1) { fs[i] = keep(i * 10); }
assert(fs[0]() == 0, "Expected 0");
assert(fs[1]() == 10, "Expected 10");
assert(fs[2]() == 20, "Expected 20");

var shared = [nil, nil], j = 0;
loop (nil; j < 2; j += 1) {
    def k = j * 10;
    shared[j] = fun () -> k;
}
assert(
    shared[0]() == 0 && shared[1]() == 10,
    "Expected each pass of a block to have its own names"
);

def counters = [];
for (step in 1..4) {
    var reached = 0;
    counters.push(fun () -> { reached += step; ret reached; });
}
counters[0]();
assert(counters[0]() == 2 && counters[2]() == 3, "Expected each closure to keep its own variable");
