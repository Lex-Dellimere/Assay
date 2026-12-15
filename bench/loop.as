# arithmetic: ten million passes of a loop that adds a remainder

fn run() {
    var sum = 0
    for i in 0..10000000 { sum += i % 7 }
    return sum
}

print(run())
