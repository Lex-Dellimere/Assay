# a parameter of type any is tried with nil and the other small values

fn size(x: any) -> int { len(x) }

print(size("abc"))
