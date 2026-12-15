# arrays: push three million numbers, then add them up

fn run() -> int {
    let items = []
    for i in 0..3000000 { items.push(i) }
    var total = 0
    for x in items { total += x }
    return total
}

print(run())
