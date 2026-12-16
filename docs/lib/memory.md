# memory

`use memory`

A simulated memory of bytes, and pointers that read and write the records of a device in it.
Each task has its own memory. Every byte starts at 0, and the run starts from a memory the
check pass left as it found it.

- `memory.at(T, address)` returns a pointer to the record of type `T` at `address`, a whole
  number below 2 to the power of 48. `T` is a record whose fields are types of bits and whose
  layout has a fixed size. The first pointer to `T` at an address writes the `reset` value of
  each field there. Two pointers to the same type and address are equal.
- `p.field` reads the field from the bytes of the record, and `p.field = v` writes it.
- `memory.read(address, count)` returns `count` bytes as a string, from 0 to 1048576 of them,
  and `memory.write(address, text)` writes the bytes of a string.

After the type of a field a record may say how a device holds it:

- `ro`: the device only gives it, and a write is a fault: `timer.count is read only`.
- `wo`: the device only takes it, and a read is a fault: `port.data is write only`.
- `w1c`: each 1 bit that a write gives clears that bit.
- `reset n`: the field holds `n` before the first write.

## A pointer and its bytes

A pointer holds a record type and an address. Each read of a field decodes the bytes at the
address by the layout of the type, and each write encodes the field back into those bytes.

```mermaid
flowchart LR
    P["pointer<br/>type uart<br/>address 4096"]
    T["record type uart<br/>data u8 wo<br/>status u8 ro reset 96<br/>flags u8 w1c reset 255"]
    B0["byte 4096<br/>data"]
    B1["byte 4097<br/>status"]
    B2["byte 4098<br/>flags"]
    P -->|"layout"| T
    P -->|"address"| B0
    B0 --- B1
    B1 --- B2
    T -.->|"fields in order"| B0
```

## Placing a record

```assay
use memory
use bytes

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    flags: u8 w1c reset 255
} little

let port = memory.at(uart, 4096)
print(port.status)
print(port.flags)
print(bytes.hex_encode(memory.read(4096, 3)))
print(bytes.hex_encode(memory.read(4099, 1)))
```

```output
96
255
0060ff
00
```

- `use memory` and `use bytes` bring in the pointers and `bytes.hex_encode`.
- `type uart` is a record of three fields of one byte each. `data` is `wo` and has no `reset`,
  so it starts at 0. `status` is `ro` and starts at 96. `flags` is `w1c` and starts at 255.
  The word `little` after the braces names a byte order, which these one byte fields do not
  use.
- `memory.at(uart, 4096)` returns a pointer to the record at address 4096. It is the first
  pointer to `uart` at that address, so it writes the reset value of each field into bytes
  4096 to 4098.
- `print(port.status)` reads the field from byte 4097 and prints `96`.
- `print(port.flags)` reads byte 4098 and prints `255`.
- `bytes.hex_encode(memory.read(4096, 3))` reads the three bytes of the record and prints them
  as hex text. The bytes are 0 for `data`, 0x60 for `status` and 0xff for `flags`, so it prints
  `0060ff`.
- The last line reads the byte at 4099, which is past the record and was never written. It
  holds 0 and prints `00`.

## Plain fields and byte order

A field with no word after its type is a plain field. It reads back what was written.

```assay
use memory
use bytes

type low = { count: u16, limit: u16 } little
type high = { count: u16, limit: u16 } big

let a = memory.at(low, 4096)
let b = memory.at(high, 8192)
a.count = 258
b.count = 258
a.limit = 1000
b.limit = 1000
print(a.count, b.count)
print(bytes.hex_encode(memory.read(4096, 4)))
print(bytes.hex_encode(memory.read(8192, 4)))
```

```output
258 258
0201e803
010203e8
```

- `low` and `high` hold the same two `u16` fields. `low` puts the low byte of each field first
  and `high` puts the high byte first.
- `memory.at` places `low` at 4096 and `high` at 8192. Each is a four byte record.
- `a.count = 258` and `b.count = 258` write the number 258, which is 0x0102, into the first
  two bytes of each record. The two `limit` lines write 1000, which is 0x03e8, into the last
  two bytes.
- `print(a.count, b.count)` reads both fields back and prints `258 258`. The byte order does
  not change the number that a field holds.
- `memory.read(4096, 4)` returns the four bytes of `low`. Its hex is `0201e803`, with the low
  byte of each field first.
- `memory.read(8192, 4)` returns the four bytes of `high`. Its hex is `010203e8`, with the
  high byte of each field first.

## Write one to clear

A write to a `w1c` field clears each bit that the written number holds as 1, and leaves the
other bits as they were.

```assay
use memory

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    flags: u8 w1c reset 255
} little

let port = memory.at(uart, 4096)
print(port.flags)
port.flags = 15
print(port.flags)
port.flags = 15
print(port.flags)
port.flags = 240
print(port.flags)
```

```output
255
240
240
0
```

- The first `print` shows `flags` at its reset value 255, which is eight bits set.
- `port.flags = 15` writes 0b00001111. The low four bits of the field are 1 in the write, so
  they clear. The field is 0b11110000, and the second `print` shows `240`.
- The second `port.flags = 15` writes the same bits again. Those bits are already 0 in the
  field, so nothing changes and the third `print` shows `240`.
- `port.flags = 240` writes 0b11110000. It clears the four bits that were still set, and the
  last `print` shows `0`.

## Read only and write only fields

A write to an `ro` field is a fault. This program writes `count` of a `timer`:

```text
use memory

type timer = { count: u8 ro reset 7 } little

let t = memory.at(timer, 4096)
print(t.count)
t.count = 1
```

The `print` writes `7` and the write on the last line ends the program:

```text
7
readonly.as:7:3: error: timer.count is read only
   │
 7 │ t.count = 1
   │   ^
  in top level (readonly.as:7)
```

A read of a `wo` field is a fault. This program reads `data` of a `port`:

```text
use memory

type port = { data: u8 wo } little

let p = memory.at(port, 4096)
p.data = 65
print(p.data)
```

The write on line 6 passes and the read on line 7 ends the program:

```text
writeonly.as:7:9: error: port.data is write only
   │
 7 │ print(p.data)
   │         ^
  in top level (writeonly.as:7)
```

- The first line of each message gives the file, the line and the column of the access, then
  the field in the form `type.field` and the rule it broke.
- `memory.read` and `memory.write` read and write bytes by address and do not follow these
  rules.

## Two pointers to one record

```assay
use memory
use bytes

type pair = { a: u8, b: u8 } little

let p = memory.at(pair, 4096)
let q = memory.at(pair, 4096)
print(p == q)
p.a = 9
print(q.a)
q.b = 5
print(p.b)
print(bytes.hex_encode(memory.read(4096, 2)))
let r = memory.at(pair, 4098)
print(p == r)
```

```output
true
9
5
0905
false
```

- `p` and `q` are pointers to the same type at the same address, so `p == q` prints `true`. The
  second `memory.at` does not write the reset values again.
- `p.a = 9` writes byte 4096. `q.a` reads that byte and prints `9`.
- `q.b = 5` writes byte 4097. `p.b` reads it and prints `5`.
- `memory.read(4096, 2)` shows both writes in the two bytes, `09` and `05`, and prints `0905`.
- `r` has the same type at address 4098, so `p == r` prints `false`.
