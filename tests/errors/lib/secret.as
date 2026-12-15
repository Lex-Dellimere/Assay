pub type box = { n: num }

pub fn outer(b: box) -> num { inner(b.n) }

fn inner(n: num) -> num { n * 2 }

fn peek(b: box) -> num { b.n }
