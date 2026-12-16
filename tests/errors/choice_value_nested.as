# a value in a pattern is a name or any

type parsed = ok(int) | empty

fn width(p: parsed) -> int {
    when p {
        ok(1) -> 1
        else -> 0
    }
}
