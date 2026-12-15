# try gives the value of its expression, or of the catch part when error raises a failure

assert(try 1 + 1 catch e { 0 } == 2, "Expected the value of the expression")
assert(try error("no") catch e { 7 } == 7, "Expected the value of the catch part")

let caught = try error("went wrong", ["code": 3]) catch e { e }
assert(caught.message == "went wrong", "Expected the message")
assert(caught.data["code"] == 3, "Expected the data")
assert(caught.line == 6, "Expected the line of the error")
assert(caught.file.ends("errors.as"), "Expected the file of the error")
assert(type(caught.trace) == "array" and len(caught.trace) == 1, "Expected one trace entry")
assert(caught.trace[0].starts("in top level"), "Expected the top level in the trace")
assert(try error("x") catch e { e.data } == nil, "Expected nil data when none is given")

let fs = import "fs"
let missing = try fs.read("/no/such/file") catch e { e }
assert(missing.data == "not_found", "Expected the kind of a library failure as data")
assert(missing.message.starts("fs.read: "), "Expected the name of the function in the message")

fn deep(n: int) -> int where n >= 0 {
    when { n == 0 -> error("bottom", n), else -> deep(n - 1) + 1 }
}
let from_calls = try deep(5) catch e { e }
assert(from_calls.message == "bottom", "Expected a failure from six calls down")
assert(len(from_calls.trace) == 7, "Expected a trace entry for each call and the top level")
assert(from_calls.trace[0].starts("in deep"), "Expected the innermost call first")

let again = try {
    try error("first", 1) catch e { error(e) }
} catch outer { outer }
assert(again.message == "first" and again.data == 1, "Expected error(e) to raise e again")
assert(again.line == 29, "Expected the line where the failure was first raised")

let nested = try {
    let inner = try error("inner") catch e { "handled" }
    error(inner + " then outer")
} catch e { e.message }
assert(nested == "handled then outer", "Expected the inner try to end before the outer failure")

let in_handler = try {
    try error("one") catch e { error("two") }
} catch outer { outer.message }
assert(in_handler == "two", "Expected a failure in a catch part to reach the outer try")

var runs = 0
let picked = []
for i in 0..6 {
    try {
        when {
            i == 1 -> { continue }
            i == 4 -> { break }
        }
        when { i == 2 -> { error("skip") } }
        picked.push(i)
    } catch e {
        runs += 1
    }
}
assert(picked.join(",") == "0,3" and runs == 1, "Expected break and continue to leave a try")
assert(try error("after the loop") catch e { "ok" } == "ok", "Expected try to work after them")

fn early(x: num) -> str {
    try {
        when { x > 0 -> { return "positive" } }
        error("not positive")
    } catch e {
        return e.message
    }
}
assert(
    early(1) == "positive" and early(0) == "not positive",
    "Expected return inside try and catch"
)
assert(try error("still caught") catch e { "yes" } == "yes", "Expected return to leave its try")

fn make() -> nil {
    var held = 5
    fn get() { held }
    held = 6
    error("leave", get)
}
let kept = try make() catch e { e.data }
assert(kept() == 6, "Expected a closure to keep its names after a failure left the function")

var total = 0
for i in 0..2000 {
    total += try when { i % 2 == 0 -> error("even"), else -> 1 } catch e { 0 }
}
assert(total == 1000, "Expected many caught failures in a loop")
