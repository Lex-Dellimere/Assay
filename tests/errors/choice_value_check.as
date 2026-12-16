# the check pass tries each alternative with the small values of its type

type parsed = ok(int) | bad(str) | empty

fn first(p: parsed) -> str {
    when p {
        ok(n) -> "number {n}"
        bad(why) -> why[0]
        empty -> "empty"
    }
}

print(first(ok(1)))
