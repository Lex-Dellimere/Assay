# closures keep the variables they capture

fn make_counter() -> fn {
    var n = 0
    return fn () {
        n += 1
        return n
    }
}

let next = make_counter()
next()
print("count is {next()}")
