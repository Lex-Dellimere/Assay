# method calls: six million calls that read a field through a method of a record

type zoo = { a: int, b: int, c: int }

fn get_a(z: zoo) -> int { z.a }
fn get_b(z: zoo) -> int { z.b }
fn get_c(z: zoo) -> int { z.c }

fn run() -> int {
    let z = zoo { a: 1, b: 2, c: 3 }
    var sum = 0
    for i in 0..2000000 { sum += z.get_a() + z.get_b() + z.get_c() }
    return sum
}

print(run())
