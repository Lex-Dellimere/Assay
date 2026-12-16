# a name bound in a pattern is read

type parsed = ok(int) | empty

fn width(p: parsed) -> int {
    when p {
        ok(n) -> 1
        empty -> 0
    }
}
