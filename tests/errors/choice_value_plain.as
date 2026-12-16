# only an alternative with a value takes a name in a pattern

type parsed = ok(int) | empty

fn width(p: parsed) -> int {
    when p {
        empty(x) -> 1
        else -> 0
    }
}
