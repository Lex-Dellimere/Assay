`calls nest far deeper than the starting stack and the stack stays correct`

def depth = fun (n) -> cond { n == 0: 0, else: 1 + depth(n - 1) };
assert(depth(50000) == 50000, "Expected a deep recursion to finish");

def sum = fun (n, acc) -> cond { n == 0: acc, else: sum(n - 1, acc + n) };
assert(sum(1000, 0) == 500500, "Expected accumulating recursion to add up");

def make = fun (n) -> {
    def keep = n;
    def get = fun () -> keep;
    ret get;
};
var items = [nil, nil, nil], i = 0;
loop (nil; i < 3; i += 1) { items[i] = make(i); }
def walk = fun (n) -> cond { n == 0: items[2](), else: walk(n - 1) };
assert(walk(30000) == 2, "Expected closures to survive stack growth");
