`def binds a constant, var binds a name that can change, and each lives in its block`

def a = 42, b = true, n = nil;
def f = fun () -> 1;
def add = fun (x, y) -> x + y;

assert(a == 42, "Expected a == 42");
assert(b, "Expected b == true");
assert(?n, "Expected n to be nil");
assert(f() == 1, "Expected the result 1");
assert(add(a, a) == 84, "Expected the result 84");

var count = 0;
count = count + 1;
count += 1;
assert(count == 2, "Expected a var to change");

var seen = 0;
{
    def inner = 5;
    seen = inner;
}
{
    def inner = 6;
    seen += inner;
}
assert(seen == 11, "Expected two blocks to each define their own inner");

def outer_fun = fun () -> {
    def step = 2;
    def helper = fun (v) -> v * step;
    ret helper(4);
};
assert(outer_fun() == 8, "Expected a function to see the constants around it");

def later = fun () -> below + 1;
def below = 41;
assert(later() == 42, "Expected a function to use a name defined further down");

def fact = fun (k) -> cond { k < 2: 1, else: k * fact(k - 1) };
assert(fact(5) == 120, "Expected a function to see its own name");
def local_fact = fun () -> {
    def go = fun (k) -> cond { k < 2: 1, else: k * go(k - 1) };
    ret go(4);
};
assert(local_fact() == 24, "Expected a function defined in a block to see its own name");
