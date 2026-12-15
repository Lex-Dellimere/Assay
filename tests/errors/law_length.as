# a test that faults on a body of no bytes breaks the law that decode never faults

type head = { length: u8 }
type frame = { head: head, body: bytes(head.length) } where first(it.body) > 0
fn first(text: str) -> int { text[0] }
print(1)
