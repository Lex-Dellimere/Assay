`draws the Mandelbrot set as text. escape only computes with numbers, so it runs as machine code`

def escape = fun (x: num, y: num, limit: int): int -> {
    var a = 0, b = 0, steps = 0;
    loop (nil; steps < limit && a * a + b * b <= 4; steps += 1) {
        def next = a * a - b * b + x;
        b = 2 * a * b + y;
        a = next;
    }
    ret steps;
};

check escape(0, 0, 50) == 50;
check escape(2, 2, 50) == 1;

def shades = " .:-=+*#%@";
for (row in 0..21) {
    def line = [];
    for (col in 0..64) {
        def steps = escape(col / 64 * 3.2 - 2.2, row / 21 * 2.4 - 1.2, 90);
        def shade = (steps - steps % 10) / 10;
        line.push(shades.slice(shade, shade + 1));
    }
    printf("?\n", line.join());
}
