`loops are expressions: they yield their initial value, or the value of break and continue`

var n = 3;
def untouched = loop (7; n > 0; n -= 1) { };
assert(untouched == 7, "Expected the initial value");

def found = loop (nil; true; nil) { break 41 + 1; };
assert(found == 42, "Expected the break value");

var i = 0;
def last = loop (0; i < 5; i += 1) {
    cond {
        i == 2: { continue i * 100; },
        else: { }
    }
};
assert(last == 200, "Expected the last continue value");
assert(i == 5, "Expected the loop to run to the end");

var a = 0;
var outer = 0;
var inner = 0;
loop (nil; a < 3; a += 1) {
    var b = 0;
    loop (nil; b < 4; b += 1) {
        cond { b == 2: { break nil; }, else: { } }
        inner += 1;
    }
    outer += 1;
}
assert(outer == 3, "Expected 3 outer passes");
assert(inner == 6, "Expected break to leave only the inner loop");
