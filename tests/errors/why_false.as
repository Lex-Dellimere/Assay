# the first line names the parameter that is false in each failing call

fn negate(on: bool) -> bool
    gives r: r != on
{
    when { on -> false, else -> false }
}

print(negate(true))
