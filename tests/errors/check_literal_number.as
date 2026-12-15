# a number that a function writes is a value that the check pass tries

fn pick(n: int) -> int {
    when {
        n == 4041 -> [][0]
        else -> n
    }
}

print(pick(1))
