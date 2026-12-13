`compound assignment works on names of any function, on properties and on items`

var n = 10;
n += 5;
n -= 3;
n *= 2;
n /= 4;
n %= 4;
assert(n == 2, "Expected each operator on a top level name");

def make = fun () -> {
    var count = 0;
    ret fun (by) -> { count += by; ret count; };
};
def step = make();
step(2);
assert(step(3) == 5, "Expected += on a name of the enclosing function");

def bump = fun () -> { n += 1; };
bump();
assert(n == 3, "Expected += on a top level name inside a function");

def o = new nil { hits: 1, name: "o" };
o.hits += 4;
o.hits *= 3;
o.name += "k";
assert(o.hits == 15 && o.name == "ok", "Expected compound assignment on a property");

def a = [1, 2, 3], i = 0;
a[1] += 10;
a[i + 2] -= 1;
a[0] %= 1;
assert(a.join(",") == "0,12,2", "Expected compound assignment on an item");

def m = ["k": 1];
m["k"] += 1;
m["k"] *= 21;
assert(m["k"] == 42, "Expected compound assignment on a map entry");

var calls = 0;
def pick = fun () -> { calls += 1; ret a; };
pick()[0] += 5;
assert(calls == 1 && a[0] == 5, "Expected the target to be evaluated once");

var text = "a";
text += "b";
assert(text == "ab", "Expected += to join strings");

var later = fun () -> { var v = 1; v += later_value(); ret v; };
def later_value = fun () -> 41;
assert(later() == 42, "Expected the right side of += to be a call");
