`for loops visit the items of arrays, strings, maps and ranges and are expressions`

var sum = 0;
for (x in [1, 2, 3]) { sum += x; }
assert(sum == 6, "Expected each item");
for (x in [4]) { sum += x; }
assert(sum == 10, "Expected a second loop to define the same name again");

def pairs = [];
for (i, v in ["a", "b"]) { pairs.push(str(i) + v); }
assert(pairs.join(" ") == "0a 1b", "Expected the index with each item");

var vals = 0;
var keys = "";
for (k in ["x": 1, "y": 2]) { keys = keys + k; }
for (k, v in ["x": 1, "y": 2]) { vals += v; }
assert(keys == "xy" && vals == 3, "Expected the keys alone and the keys with their values");

var count = 0;
for (i in 0..5) { count += i; }
assert(count == 10, "Expected 0 to 4");
for (i in 5..5) { count = -1; }
for (i in 5..0) { count = -1; }
assert(count == 10, "Expected an empty range to run nothing");
for (i in 0.5..3) { count += i; }
assert(count == 14.5, "Expected a range to step by one from its start");
def lo = 2;
var hi = 4;
var steps = 0;
for (i in lo..hi + 1) { steps += 1; hi = 100; }
assert(steps == 3, "Expected the end of a range to be read once");

def found = for (x in [4, 8, 15, 16]) { cond { x % 2 == 1: { break x; } } };
assert(found == 15, "Expected the break value");
def none = for (x in [2, 4]) { cond { x % 2 == 1: { break x; } } };
assert(?none, "Expected nil when no break runs");
def kept = for (x in [1, 2]) { continue 99; };
assert(?kept, "Expected continue to leave the value nil");

def evens = [];
for (x in [1, 2, 3, 4, 5, 6]) {
    cond { x % 2 == 1: { continue; } }
    evens.push(x);
}
assert(evens.join(",") == "2,4,6", "Expected continue to skip to the next item");

var grid = 0;
for (r in 0..3) {
    for (c in 0..3) {
        cond { c > r: { break; } }
        grid += 1;
    }
}
assert(grid == 6, "Expected break to leave only the inner loop");

var growing = [1, 2, 3], visits = 0;
for (x in growing) {
    visits += 1;
    cond { #growing < 6: { growing.push(x); } }
}
assert(visits == 6, "Expected items added during the loop to be visited");
def shrinking = [1, 2, 3, 4];
visits = 0;
for (x in shrinking) { shrinking.pop(); visits += 1; }
assert(visits == 2, "Expected the loop to stop at the new end");

def makers = [];
for (i in 0..3) { makers.push(fun () -> i); }
assert(makers[0]() == 0 && makers[2]() == 2, "Expected each pass to have its own loop name");

def in_fun = fun (items) -> {
    var total = 0;
    for (i, x in items) { total += i * x; }
    ret total;
};
assert(in_fun([5, 6, 7]) == 20, "Expected a for loop inside a function");
def first_big = fun (items) -> {
    for (x in items) { cond { x > 10: { ret x; } } }
    ret nil;
};
assert(first_big([3, 30, 300]) == 30, "Expected ret to leave the loop and the function");
