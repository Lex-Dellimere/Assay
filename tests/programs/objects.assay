`objects share the layout of their trait and look names up through it`

def Animal = new nil {
    legs: 4,
    describe: fun () -> self.legs,
    rename: fun (name) -> { self.name = name; ret self.name; }
};
def Bird = new Animal { legs: 2, name: "bird" };
def Dog = new Animal { name: "dog" };

assert(Bird.describe() == 2, "Expected the bird to use its own legs");
assert(Dog.describe() == 4, "Expected the dog to use the trait legs");
assert(Dog.rename("rex") == "rex", "Expected a rename through the trait");
assert(Dog.name == "rex", "Expected the new name");

def Plain = new nil { tag: 0 };
def Child = new Plain { x: 1 };
assert(Child.x == 1, "Expected a property next to a small trait");
assert(Child.tag == 0, "Expected a trait property");

def get = fun (o) -> o.x;
def p1 = new nil { x: 1 }, p2 = new nil { y: 0, x: 2 }, p3 = new nil { z: 0, y: 0, x: 3 };
var n = 0;
var total = 0;
loop (nil; n < 30; n += 1) {
    total += get(p1) + get(p2) + get(p3);
}
assert(total == 180, "Expected lookups to stay right through the inline caches");

def Counter = new nil { count: 0, bump: fun () -> { self.count += 1; ret self.count; } };
def mine = new Counter { count: 10 };
assert(mine.bump() == 11 && Counter.count == 0, "Expected an object to change its own property");
Counter.count = 5;
assert(Counter.count == 5 && mine.count == 11, "Expected a trait to change its own property");
