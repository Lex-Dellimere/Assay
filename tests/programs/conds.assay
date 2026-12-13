`cond picks the first arm whose test is true, as an expression and as a statement`

def a = 1, b = -3;
var test2 = nil;
var test1 = nil;

test1 = cond {
    b > 0: 1,
    b < 0: -1,
    else: 0
};

assert(test1 == -1, "Expected -1");

cond {
    a < 0: {
        test2 = -1;
    },
    a > 0: {
        test2 = 1;
    },
    else: {
        test2 = 0;
    }
}

assert(test2 == 1, "Expected 1");
