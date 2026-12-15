# a value outside the range of a built in type is refused

fn top(n: u8) -> u8 { n }
print(top([256][0]))
