# objects share the layout of their trait and look names up through it

let animal = new nil {
    legs: 4,
    describe: fn () { self.legs },
    rename: fn (name) { self.name = name; return self.name }
}
let bird = new animal { legs: 2, name: "bird" }
let dog = new animal { name: "dog" }

assert(bird.describe() == 2, "Expected the bird to use its own legs")
assert(dog.describe() == 4, "Expected the dog to use the trait legs")
assert(dog.rename("rex") == "rex", "Expected a rename through the trait")
assert(dog.name == "rex", "Expected the new name")

let plain = new nil { tag: 0 }
let child = new plain { x: 1 }
assert(child.x == 1, "Expected a property next to a small trait")
assert(child.tag == 0, "Expected a trait property")

fn get(o: object) -> any { o.x }
let p1 = new nil { x: 1 }, p2 = new nil { y: 0, x: 2 }, p3 = new nil { z: 0, y: 0, x: 3 }
var n = 0
var total = 0
for n < 30 {
    total += get(p1) + get(p2) + get(p3)
    n += 1
}
assert(total == 180, "Expected lookups to stay right through the inline caches")

let counter = new nil { count: 0, bump: fn () { self.count += 1; return self.count } }
let mine = new counter { count: 10 }
assert(mine.bump() == 11 and counter.count == 0, "Expected an object to change its own property")
counter.count = 5
assert(counter.count == 5 and mine.count == 11, "Expected a trait to change its own property")
