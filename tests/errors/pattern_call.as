# a pattern is a literal or a constant, not a call

fn limit() -> int { 1 }
let x = 1
print(when x { limit() -> "call", else -> "no" })
