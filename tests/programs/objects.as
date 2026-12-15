# objects share the layout of their trait and look names up through it

let Animal = new nil {
    legs: 4,
    describe: fn () { self.legs },
    rename: fn (name) { self.name = name; return self.name }
}
let Bird = new Animal { legs: 2, name: "bird" }
let Dog = new Animal { name: "dog" }

assert(Bird.describe() == 2, "Expected the bird to use its own legs")
assert(Dog.describe() == 4, "Expected the dog to use the trait legs")
assert(Dog.rename("rex") == "rex", "Expected a rename through the trait")
assert(Dog.name == "rex", "Expected the new name")

let Plain = new nil { tag: 0 }
let Child = new Plain { x: 1 }
assert(Child.x == 1, "Expected a property next to a small trait")
assert(Child.tag == 0, "Expected a trait property")

fn get(o) { o.x }
let p1 = new nil { x: 1 }, p2 = new nil { y: 0, x: 2 }, p3 = new nil { z: 0, y: 0, x: 3 }
var n = 0
var total = 0
for n < 30 {
    total += get(p1) + get(p2) + get(p3)
    n += 1
}
assert(total == 180, "Expected lookups to stay right through the inline caches")

let Counter = new nil { count: 0, bump: fn () { self.count += 1; return self.count } }
let mine = new Counter { count: 10 }
assert(mine.bump() == 11 and Counter.count == 0, "Expected an object to change its own property")
Counter.count = 5
assert(Counter.count == 5 and mine.count == 11, "Expected a trait to change its own property")
