# a runtime error lists the calls that led to it

type holder = { a: int }

fn boom(x: record) -> any { x.missing }
fn outer(x: record) -> any { boom(x) + 1 }
fn run(h: holder, v: record) -> any { outer(v) }

print("start")
holder { a: 0 }.run(holder { a: 1 })
