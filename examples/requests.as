# each request is handled in a gc region so what it makes is freed when it ends

use gc

fn handle(line: str) -> int {
    let words = line.split()
    let sizes = words.map(fn (w) { len(w) })
    return sizes.fold(fn (a, b) { a + b }, 0)
}

let lines = ["get /index", "post /form name=ann", "get /about"]

gc.collect()
let before = gc.stats()["objects"]

var total = 0
for line in lines {
    total += gc.region(fn () { handle(line) })
}
let after_region = gc.stats()["objects"]

for line in lines {
    total += handle(line)
}
let after_plain = gc.stats()["objects"]

print("objects before", before)
print("objects after the region loop", after_region)
print("objects after the plain loop", after_plain)
print("total of the handle results", total)
