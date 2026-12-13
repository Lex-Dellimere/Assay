`a guard says what a parameter or a result must be: a kind, or a function that tests it`

def half = fun (n: num): num -> n / 2;
assert(half(3) == 1.5, "Expected a num to pass");

def nth = fun (items: array, at: int) -> cond { at >= 0 && at < #items: items[at], else: nil };
assert(nth([7, 8], 1) == 8, "Expected an array and an int to pass");

def label = fun (name: str, on: bool, extra: map, f: fun, o: object, z: nil, x: any) -> name;
assert(label("a", true, [:], half, new nil { }, nil, 5) == "a", "Expected each kind to pass");

def size = fun (text: ?str): int -> cond { ?text: 0, else: #text };
assert(size(nil) == 0 && size("abc") == 3, "Expected ? to let nil through");

def nat = fun (n: int) -> n >= 0;
def even = fun (n: nat) -> n % 2 == 0;
def halve = fun (n: even): nat -> n / 2;
assert(halve(10) == 5, "Expected a guard that is a function, itself guarded by another");

def pick = fun (n: ?nat): ?nat -> n;
assert(?pick(nil) && pick(3) == 3, "Expected ? with a guard by name");

def greet = fun (name: str, mark: str = "!", times: nat = 1) -> (name + mark).repeat(times);
assert(greet("hi") == "hi!", "Expected the defaults");
assert(greet("hi", "?") == "hi?", "Expected the first default to be replaced");
assert(greet("hi", ".", 2) == "hi.hi.", "Expected both defaults to be replaced");

def grow = fun (items: array, by = #items) -> items.concat(items).slice(0, #items + by);
assert(#grow([1, 2]) == 4 && #grow([1, 2], 1) == 3, "Expected a default that reads a parameter");

def method_holder = new nil {
    scale: fun (k: num): num -> self.base * k,
    base: 3
};
assert(method_holder.scale(2) == 6, "Expected guards on a method");

def inner_guard = fun () -> {
    def small = fun (n: int) -> n < 10;
    def use = fun (n: small) -> n + 1;
    ret use(4);
};
assert(inner_guard() == 5, "Expected a guard defined inside a function");
