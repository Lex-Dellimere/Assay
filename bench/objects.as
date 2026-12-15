# objects: one and a half million small objects, each used once and dropped

fn run() {
    let Point = new nil { len2: fn () { self.x * self.x + self.y * self.y } }
    var total = 0
    for i in 0..1500000 {
        let p = new Point { x: i % 10, y: 2 }
        total += p.len2()
    }
    return total
}

print(run())
