# a pub type whose test the file that uses it never defines
pub type small = int where it < 10

pub fn make(n: int) -> small { when { n < 10 -> n, else -> 0 } }
