# draws the mandelbrot set as text. escape only computes with numbers, so it runs as machine code

fn escape(x: num, y: num, limit: int) -> int {
    var a = 0, b = 0, steps = 0
    for steps < limit and a * a + b * b <= 4 {
        let next = a * a - b * b + x
        b = 2 * a * b + y
        a = next
        steps += 1
    }
    return steps
}

check escape(0, 0, 50) == 50
check escape(2, 2, 50) == 1

let shades = " .:-=+*#%@"
for row in 0..21 {
    let line = []
    for col in 0..64 {
        let steps = escape(col / 64 * 3.2 - 2.2, row / 21 * 2.4 - 1.2, 90)
        let shade = (steps - steps % 10) / 10
        line.push(shades.slice(shade, shade + 1))
    }
    print(line.join())
}
