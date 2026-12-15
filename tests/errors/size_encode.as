# a value of the wrong size cannot be encoded

type head = { length: u8 }
type frame = { head: head, body: bytes(head.length) }
print(frame.encode(frame { head: head { length: 1 }, body: "a" }))
let broken = frame { head: head { length: 1 }, body: "a" }
broken.body = "abc"
print(frame.encode(broken))
