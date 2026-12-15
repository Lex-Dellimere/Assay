# the collector runs when asked, follows a policy and waits while a function holds it
use gc

fn roomy(kept: num, runs: num) -> num { kept * 8 + 4000000 }

let before = gc.stats()["runs"]
gc.collect()
assert(gc.stats()["runs"] == before + 1, "Expected gc.collect to run the collector")

gc.policy(roomy)
var made = []
for i in 0..200000 {
    made.push([i])
    when { len(made) > 1000 -> { made = [] } }
}
assert(gc.stats()["runs"] > before + 1, "Expected the collector to run under a policy")

let held = gc.hold(fn () {
    let start = gc.stats()["runs"]
    let junk = []
    for i in 0..100000 { junk.push([i]) }
    gc.stats()["runs"] == start
})
assert(held, "Expected no collection while held")

let refused = try gc.policy(fn (a, b) { a }) catch e { e.data }
assert(refused == "policy", "Expected a policy that is no machine code to fail")
gc.policy(nil)
