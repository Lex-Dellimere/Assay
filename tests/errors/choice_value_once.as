# the value of an alternative is not a once type

type packet = { id: u8 } once
type parsed = ok(packet) | empty
