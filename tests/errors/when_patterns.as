# each arm of a when with subjects gives a pattern for each subject

fn both(a: bool, b: bool) -> int {
    when a, b {
        true, true -> 3
        false -> 0
        else -> 1
    }
}

print(both(true, true))
