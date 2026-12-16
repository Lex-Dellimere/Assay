# a value that fails the where test of a pub type of another file
use where_lib

fn double(n: where_lib.small) -> int { n * 2 }

print(double(40))
