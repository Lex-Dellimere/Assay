`what counts as a use of a name, and which names may stay unused`

def spare = 1;
var idle = 2;

def make_reader = fun () -> {
    def held = 7;
    ret fun () -> held;
};
assert(make_reader()() == 7, "Expected a read by a closure to count as a use");

def make_counter = fun () -> {
    var ticks = 0;
    ret fun () -> { ticks += 1; ret ticks; };
};
def tick = make_counter();
tick();
assert(tick() == 2, "Expected an assignment by a closure to count as a change");

def spin = fun (times) -> {
    var turns = 0;
    for (i in 0..times) { turns += 1; }
    ret times;
};
assert(spin(3) == 3, "Expected a compound assignment to read its name");

def last_of = fun (items) -> {
    var last = nil;
    for (item in items) { last = item; }
    ret last;
};
assert(last_of([4, 5]) == 5, "Expected an assigned var that is read to load");

def make_child = fun () -> {
    def Base = new nil { kind: "base" };
    ret new Base { };
};
assert(make_child().kind == "base", "Expected a trait name to count as a use");

def clamp = fun (value) -> {
    def small = fun (n: int) -> n < 10;
    def pass = fun (n: small) -> n;
    ret pass(value);
};
assert(clamp(3) == 3, "Expected a guard name to count as a use");

def ignore = fun (left, right) -> 1;
def safe = try error("stop") catch (problem) 0;
for (index, entry in [1]) { }
assert(ignore(1, 2) + safe == 1, "Expected parameters, loop names and catch names to stay unused");
