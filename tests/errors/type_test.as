# a value that fails the test of a type is refused at the call

type even = int where it % 2 == 0
fn half(n: even) -> int { n / 2 }
half([3][0])
