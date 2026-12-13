`the check pass tries guarded functions on small values and runs each check before the program`

def nat = fun (n: int) -> n >= 0;
def word = fun (s: str) -> #s > 0 && !s.has(" ");

def fact = fun (n: nat): nat -> cond { n == 0: 1, else: n * fact(n - 1) };
def shout = fun (s: word): word -> s.upper() + "!";
def clamp = fun (n: num, low: num = 0, high: num = 1): num -> cond {
    n < low: low,
    n > high: high,
    else: n
};
def safe_first = fun (items: array) -> cond { #items == 0: nil, else: items[0] };
def must_be_set = fun (key: str, table: map) -> table[key] ?? error("no " + key, "missing");

check fact(5) == 120;
check shout("hey") == "HEY!";
check clamp(5) == 1 && clamp(-5) == 0 && clamp(0.5) == 0.5;
check fun (n: nat) -> fact(n + 1) == (n + 1) * fact(n);
check fun (n: num, low: num, high: num) -> low > high || (clamp(n, low, high) >= low);
check fun (items: array) -> ?safe_first(items) == (#items == 0);

var runs = 0;
def counted = fun (n: int) -> { runs += 1; ret n; };
counted(1);
assert(runs == 1, "Expected the check pass to leave no trace in the program");

def needs_world = fun (path: str): str -> (import "fs").read(path);
def loud = fun (n: int): int -> { printf("never printed by a check ?\n", n); ret n; };
check loud(2) == 2;
