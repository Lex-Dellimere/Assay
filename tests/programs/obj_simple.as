# properties of an object without a trait

let bar = new nil {
    a: 2,
    b: 3
}

let A = bar.a
let B = bar.b

assert(A != B, "Expected A neq B")
