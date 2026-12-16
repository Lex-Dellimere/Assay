# a spawn with an argument of the wrong kind is a load error

fn f(n: int) -> int { n }
let t = spawn f("x")
print(t.wait())
