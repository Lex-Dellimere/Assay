# fixed code calls fixed functions

fn plain(n: num) -> num { n }

fixed fn twice(n: num) -> num { plain(n) }

print(twice(1))
