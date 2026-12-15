# the check pass tries a guarded function on small values and shows the one that fails

fn first(items: array) -> any { items[0] }
print("this line never runs")
