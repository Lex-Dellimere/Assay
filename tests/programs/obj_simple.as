# properties of an object without a trait

let bar = new nil {
    a: 2,
    b: 3
}

let a = bar.a
let b = bar.b

assert(a != b, "Expected A neq B")
