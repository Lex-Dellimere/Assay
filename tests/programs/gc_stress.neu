`garbage is collected while live objects, closures and arrays survive`

def keep = fun (v) -> {
    def get = fun () -> v;
    ret get;
};

var i = 0;
var head = nil;
loop (nil; i < 30000; i += 1) {
    def junk = new nil { a: i, b: [i, i + 1, i + 2] };
    cond {
        i % 3 == 0: { head = new nil { v: i, next: head, f: keep(junk) }; },
        else: { }
    }
}

var node = head;
var same = true;
var sum = 0;
var count = 0;
loop (nil; node != nil; node = node.next) {
    def held = node.f();
    count += 1;
    sum += held.a % 100;
    cond { held.a != node.v: { same = false; }, else: { } }
}
assert(count == 10000, "Expected 10000 survivors");
assert(sum == 495000, "Expected the survivor values to be intact");
assert(same, "Expected closures to keep their captured objects");

def depth = fun (n) -> cond { n == 0: 0, else: 1 + depth(n - 1) };
assert(depth(1000) == 1000, "Expected deep recursion");
