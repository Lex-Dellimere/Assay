# method calls: six million calls that read a property through self

fn run() -> int {
    let zoo = new nil {
        a: 1,
        b: 2,
        c: 3,
        get_a: fn () { self.a },
        get_b: fn () { self.b },
        get_c: fn () { self.c }
    }
    var sum = 0
    for i in 0..2000000 { sum += zoo.get_a() + zoo.get_b() + zoo.get_c() }
    return sum
}

print(run())
