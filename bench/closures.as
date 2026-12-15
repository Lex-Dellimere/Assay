# closures: make 300000 counters and call each three times

fn make(step: int) -> fn {
    var n = 0
    return fn () { n += step; return n }
}

fn run() -> int {
    var total = 0
    for i in 0..300000 {
        let next = make(i % 3)
        next()
        next()
        total += next()
    }
    return total
}

print(run())
