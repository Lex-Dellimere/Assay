`calls, indexes and properties chain, unary operators nest and functions go where values go`

def twice = fun (f) -> fun (v) -> f(f(v));
assert(twice(fun (k) -> k + 1)(5) == 7, "Expected a call on the result of a call");

def table = new nil { rows: [[1, 2], [3, 4]], get: fun (row) -> self.rows[row] };
assert(table.get(1)[0] == 3, "Expected an index on the result of a method");
assert(table.rows[0].concat([9]).reverse()[0] == 9, "Expected methods to chain");
assert((fun (a, b) -> a * b)(6, 7) == 42, "Expected a call on a function in parentheses");

assert(!false && !!true, "Expected ! to flip a boolean");
assert(!?table, "Expected ! in front of ?");
assert(- -3 == 3 && -#"abc" == -3 && ~-1 == 0, "Expected unary operators to nest");
assert(!(1 > 2) == true, "Expected ! to give a boolean");

var handler = nil;
handler = fun (v) -> v * 2;
assert(handler(4) == 8, "Expected a function on the right of an assignment");
def make = fun () -> { ret fun () -> "made"; };
assert(make()() == "made", "Expected a function after ret");
def pick = cond { true: fun () -> 1, else: fun () -> 2 };
assert(pick() == 1, "Expected a function as a cond value");

def nothing = fun () -> { ret; };
assert(?nothing(), "Expected ret alone to give nil");
var n = 0;
loop (nil; true; nil) { n += 1; cond { n > 2: { break; } } }
assert(n == 3, "Expected break alone to leave the loop");

def x=-1, y=1-x;
assert(x == -1 && y == 2, "Expected symbols written without spaces to split");
assert(0xff == 255 && 0xFF == 255 && "\x41\x6a" == "Aj", "Expected hex digits in either case");

def empty = new nil { };
def child = new empty { own: 1 };
assert(child.own == 1, "Expected an object with no properties as a trait");

def r = for (i in 0..3) { cond { i == 1: { break i * 10; } } } ?? -1;
assert(r == 10, "Expected a for loop inside an expression");
