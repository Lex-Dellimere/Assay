# a type that a macro writes can be named by the code after the call

macro make(name) { "type {name} = a | b" }

make(kind)

fn flip(k: kind) -> kind {
    when k {
        a -> b
        b -> a
    }
}

type pair = { left: kind, right: kind }

let p = pair { left: a, right: flip(a) }
assert(p.right == b, "Expected the macro type in a record and a function")
