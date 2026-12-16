# a gives test that starts with an interpolated string and ends with a string

fn pick(x: int) -> int gives r: "{r}" == "2" and "a" == "b" { return x }

print(pick(1))
