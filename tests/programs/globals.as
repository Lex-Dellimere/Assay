`top level names are shared by every function and a local of the same name hides them`

var hits = 0;
def touch = fun () -> {
    hits += 1;
    ret hits;
};
touch();
touch();
assert(hits == 2, "Expected a function to change a top level name");

def later = fun () -> defined_below * 2;
def defined_below = 21;
assert(later() == 42, "Expected a name defined further down to be visible");

def outer = fun () -> {
    def base = 7;
    def inner = fun () -> base + hits;
    ret inner();
};
assert(
    outer() == 9,
    "Expected a function to see the names of the function and of the file around it"
);

def box = new nil { value: 1 };
def bump = fun () -> { box.value = box.value + 1; };
bump();
bump();
assert(box.value == 3, "Expected shared objects to change through a function");
