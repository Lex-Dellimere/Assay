# the first line names the parameter that is nil in each failing call

fn size(text: str?) -> int
    gives r: r > 0
{
    when { text == nil -> 0, else -> len(text) + 1 }
}

print(size("ab"))
