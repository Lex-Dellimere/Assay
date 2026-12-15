# splits a sum over four tasks and adds up their answers

fn sum_squares(from: int, to: int) -> num {
    var total = 0
    for i in from..to { total += i * i }
    return total
}

let parts = [0, 1, 2, 3].map(fn (k) { spawn sum_squares(k * 25000, (k + 1) * 25000) })
let answer = parts.fold(fn (sum, t) { sum + t.wait() }, 0)
print(answer, answer == sum_squares(0, 100000))
