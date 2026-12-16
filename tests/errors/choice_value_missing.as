# a when over a choice must answer each alternative with a value

type parsed = ok(int) | bad(str) | empty

fn width(p: parsed) -> int {
    when p {
        ok(n) -> n
        empty -> 0
    }
}
