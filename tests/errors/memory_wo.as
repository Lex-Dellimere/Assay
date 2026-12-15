# a read of a field the device only takes
use memory

type port = { data: u8 wo }

let p = memory.at(port, 0)
print(p.data)
