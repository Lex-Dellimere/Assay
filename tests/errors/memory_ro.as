# a write to a field the device only reads
use memory

type timer = { count: u16 ro, load: u16 } big

let t = memory.at(timer, 4096)
t.count = 5
