# objects: one and a half million small records, each used once and dropped

type point = { x: int, y: int }

fn len2(p: point) -> int { p.x * p.x + p.y * p.y }

fn run() -> int {
    var total = 0
    for i in 0..1500000 {
        let p = point { x: i % 10, y: 2 }
        total += p.len2()
    }
    return total
}

print(run())
