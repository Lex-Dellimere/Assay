# a when over a boolean must answer true and false

fn name(b: bool) -> str {
    when b {
        true -> "yes"
    }
}

print(name(true))
