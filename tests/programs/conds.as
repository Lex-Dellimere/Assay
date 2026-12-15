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

cond { a > 0: def from_arm = a + 1; }
cond { a < 0: def never = 0; }
assert(from_arm == 2, "Expected a definition that is the whole arm of a cond");
def in_fun = fun (n) -> {
    cond { n > 0: def seen = n; }
    ret seen;
};
assert(in_fun(3) == 3 && ?in_fun(0), "Expected the same in a function");
