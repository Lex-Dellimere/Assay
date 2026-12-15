# conditions are booleans, && and || skip the right side when the left decides, ?? replaces nil

assert((nil ?? 5) == 5, "Expected the right side for nil")
assert((0 ?? 5) == 0, "Expected 0 to count as a value")
assert((false ?? 5) == false, "Expected false to count as a value")
assert((true and false) == false and (true or false), "Expected and and or")
assert((false or 7) == 7, "Expected the right side when the left is false")
assert((true and 2) == 2, "Expected the right side when the left is true")
assert(nil == nil, "Expected nil == nil to be true")
assert(0 == nil == false, "Expected ?0 to be false")
assert("x" == nil == false, "Expected a string to be non nil")
assert(not false and not not true, "Expected ! to flip a boolean")

var hits = 0
fn bump() -> bool {
    hits = hits + 1
    return true
}
false and bump()
true or bump()
1 ?? bump()
assert(hits == 0, "Expected the right side to be skipped")
nil ?? bump()
assert(hits == 1, "Expected the right side to run for nil")
