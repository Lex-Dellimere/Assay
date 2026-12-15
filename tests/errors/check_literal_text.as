# a string that a function writes is a value that the check pass tries

fn pick(text: str) -> int {
    when {
        text == "boom" -> [][0]
        else -> len(text)
    }
}

print(pick("a"))
