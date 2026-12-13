`conditions are booleans, && and || skip the right side when the left decides, ?? replaces nil`

assert((nil ?? 5) == 5, "Expected the right side for nil");
assert((0 ?? 5) == 0, "Expected 0 to count as a value");
assert((false ?? 5) == false, "Expected false to count as a value");
assert((true && false) == false && (true || false), "Expected and and or");
assert((false || 7) == 7, "Expected the right side when the left is false");
assert((true && 2) == 2, "Expected the right side when the left is true");
assert(?nil, "Expected ?nil to be true");
assert(?0 == false, "Expected ?0 to be false");
assert(?"x" == false, "Expected a string to be non nil");
assert(!false && !!true, "Expected ! to flip a boolean");

var hits = 0;
def bump = fun () -> {
    hits = hits + 1;
    ret true;
};
false && bump();
true || bump();
1 ?? bump();
assert(hits == 0, "Expected the right side to be skipped");
nil ?? bump();
assert(hits == 1, "Expected the right side to run for nil");
