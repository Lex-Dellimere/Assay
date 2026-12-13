`a loop runs as an expression and as a statement`

def m = 0;
var n = 10;
var a1 = 0;

assert(
    (loop (nil ; n > 0 ; n -= 1) {
        a1 += n;
    }) ?? a1 == 55,
    "Expected 55"
);
