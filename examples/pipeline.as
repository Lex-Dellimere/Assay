# three tasks pass numbers along two channels: one makes them, one squares them, one adds them

fn make(out: any, count: int) -> nil where type(out) == "channel" {
    for i in 1..count + 1 { out.send(i) }
    out.close()
}

fn square(inbox: any, out: any) -> nil
    where type(inbox) == "channel" and type(out) == "channel" {
        for n in inbox { out.send(n * n) }
        out.close()
    }

fn add(inbox: any) -> num where type(inbox) == "channel" {
    var total = 0
    for n in inbox { total += n }
    return total
}

let numbers = channel(8), squares = channel(8)
let maker = spawn make(numbers, 100)
let squarer = spawn square(numbers, squares)
let adder = spawn add(squares)

print("the squares of 1 to 100 add up to {adder.wait()}")
maker.wait()
squarer.wait()
