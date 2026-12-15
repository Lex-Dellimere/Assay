# a choice without numbers holds the names of its alternatives, and a when can read several subjects

type state = locked | unlocked
type event = coin | push
type kind = ping: 1 | pong: 2 as u8
type head = { kind: kind, ok: bool }

fn step(s: state, e: event) -> state {
    when s, e {
        locked, coin -> unlocked
        locked, push -> locked
        unlocked, any -> locked
    }
}

assert(locked == "locked" and unlocked == "unlocked", "expected each alternative to be its name")
assert(step(locked, coin) == unlocked, "expected a coin to unlock")
assert(step(step(locked, coin), push) == locked, "expected a push to lock")
assert(str(unlocked) == "unlocked", "expected an alternative to print as its name")

fn word(h: head) -> str {
    when h.kind, h.ok {
        ping, true -> "ping"
        ping, false -> "bad ping"
        pong, any -> "pong"
    }
}

assert(word(head { kind: ping, ok: false }) == "bad ping", "expected a field as a subject")
assert(word(head { kind: pong, ok: true }) == "pong", "expected any to match a boolean")

fn both(a: bool, b: bool) -> int {
    when a, b {
        true, true -> 3
        else -> 0
    }
}

assert(both(true, true) == 3 and both(true, false) == 0, "expected else to match the rest")

fn pick(k: kind) -> int { when k { 1 -> 10, pong -> 20 } }
assert(pick(ping) == 10 and pick(pong) == 20, "expected a literal and a name as patterns")

let r = when pick(ping), both(false, true) { 10, 0 -> "a", else -> "b" }
assert(r == "a", "expected subjects that are calls")

fn loose(n: num, flag: bool) -> str {
    when n, flag {
        1, true -> "one"
        any, false -> "off"
        else -> "other"
    }
}

assert(loose(1, true) == "one" and loose(2, false) == "off", "expected subjects of any type")
