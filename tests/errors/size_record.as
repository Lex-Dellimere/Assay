# a body that is not as long as the length says breaks the test of the record

type head = { length: u8 }
type frame = { head: head, body: bytes(head.length) }
frame { head: head { length: 2 }, body: "abc" }
