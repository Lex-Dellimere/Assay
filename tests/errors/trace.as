# a runtime error lists the calls that led to it

fn boom(x) { x.missing }
fn outer(x) { boom(x) + 1 }
let holder = new nil { run: fn (v) { outer(v) } }

print("start")
holder.run(new nil { a: 1 })
