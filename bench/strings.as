# strings: build 300000 strings, join them, split the result and change case

fn run() -> int {
    let parts = []
    for i in 0..300000 { parts.push("item " + str(i)) }
    let back = parts.join(",").split(",")
    var total = 0
    for s in back { total += len(s.upper()) }
    return total
}

print(run())
