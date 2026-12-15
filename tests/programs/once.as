# a value of a once type goes to exactly one function on every path
type mask = u32 once

var masked = 0

fn take(bits: u32) -> mask {
    masked += 1
    return bits
}

fn release(m: mask) -> nil {
    masked -= 1
    return
}

fn work(fast: bool) -> nil {
    let m = take(3)
    when {
        fast -> release(m)
        else -> release(m)
    }
}

fn early(stop: bool) -> nil {
    let m = take(1)
    when {
        stop -> {
            release(m)
            return
        }
    }
    release(m)
}

fn passed() -> mask {
    let m = take(9)
    return m
}

work(true)
work(false)
early(true)
early(false)
release(passed())
assert(masked == 0, "Expected every mask to be released")
