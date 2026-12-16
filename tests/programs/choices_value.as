# an alternative of a choice can carry a value, which a when binds and name reads
use mods.outcomes

type packet = { id: u8, size: u8 } big
type parsed = ok(packet) | bad(str) | empty
type kind = ping: 1 | pong: 2 | data: 3 as u8

let made = ok(packet { id: 1, size: 2 })
assert(str(made) == "ok(packet \{ id: 1, size: 2 })", "expected the value inside the name")
assert(str(bad("short")) == "bad(\"short\")", "expected a string in quotes")
assert(str(empty) == "empty", "expected a plain alternative to print as its name")
assert(type(made) == "parsed" and type(bad("x")) == "parsed", "expected the name of the choice")

assert(made == ok(packet { id: 1, size: 2 }), "expected equal values to be equal")
assert(made != ok(packet { id: 1, size: 3 }), "expected another value to differ")
assert(bad("a") != ok(packet { id: 1, size: 2 }), "expected another alternative to differ")
assert(bad("a") == bad("a") and bad("a") != bad("b") and bad("a") != empty, "expected a pair")

fn show(p: parsed) -> str {
    when p {
        ok(x) -> "ok {x.id} {x.size}"
        bad(why) -> "bad {why}"
        empty -> "empty"
    }
}

assert(show(made) == "ok 1 2", "expected the value to bind")
assert(show(bad("cut")) == "bad cut", "expected a string to bind")
assert(show(empty) == "empty", "expected a plain alternative to match")

fn kind_of(p: parsed) -> str {
    let word = when p {
        ok(any) -> "yes"
        bad(any) -> "no"
        empty -> "none"
    }
    return word
}

assert(kind_of(made) + kind_of(bad("x")) + kind_of(empty) == "yesnonone", "expected any to match")

fn width(a: parsed, b: parsed) -> int {
    when a, b {
        ok(x), ok(y) -> x.size + y.size
        ok(x), any -> x.size
        else -> 0
    }
}

assert(width(made, made) == 4 and width(made, empty) == 2, "expected two bound values")
assert(width(empty, made) == 0, "expected else to match the rest")

assert(parsed.name(made) == "ok" and parsed.name(bad("x")) == "bad", "expected the name")
assert(parsed.name(empty) == "empty", "expected a plain alternative name")
assert(kind.name(3) == "data" and kind.name(1) == "ping", "expected the name of a number")

assert((try kind.name(9) catch e { e.data }) == "range", "expected a number with no alternative")
assert((try parsed.name("other") catch e { e.data }) == "range", "expected a string with none")
assert((try parsed.name(4) catch e { e.data }) == "range", "expected a number to have no name")

type tree = leaf(int) | node([tree]) | blank

fn count(t: tree) -> int {
    when t {
        leaf(any) -> 1
        node(kids) -> kids.fold(fn (sum, k) { sum + count(k) }, 0)
        blank -> 0
    }
}

assert(count(node([leaf(1), node([leaf(2), blank]), blank])) == 2, "expected a recursive choice")

type holder = { found: tree }
assert(holder { found: leaf(3) }.found == leaf(3), "expected a choice as a field")

fn spot_text(o: any) -> str {
    when o {
        outcomes.found(s) -> "found {s.x} {s.y}"
        outcomes.missing(why) -> "missing {why}"
        outcomes.unknown -> "unknown"
        else -> "other"
    }
}

assert(spot_text(outcomes.look(3)) == "found 3 6", "expected a value of another file")
assert(spot_text(outcomes.look(-1)) == "missing below", "expected a string of another file")
assert(spot_text(outcomes.look(0)) == "unknown", "expected a plain alternative of another file")
assert(outcomes.found(outcomes.spot { x: 1, y: 2 }) == outcomes.look(1), "expected equal values")
assert(outcomes.outcome.name(outcomes.look(2)) == "found", "expected the name of another file")
