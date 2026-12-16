# a parameter typed with a pub type of another file that has a where test
use where_lib

type small = int where it > 100

fn double(n: where_lib.small) -> int { n * 2 }
fn large(n: small) -> int { n }

print(double(4), double(where_lib.make(3)), large(200))
