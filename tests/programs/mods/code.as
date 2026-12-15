# macros another file calls

pub macro swap(a, b) {
    return "let held = {a}\n{a} = {b}\n{b} = held"
}

pub macro repeat(count, body) {
    var out = ""
    for i in 0..num(count) {
        out = out + "{body}\n"
    }
    return out
}
