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
- `memory.read(address, count)` returns `count` bytes as a string, and
  `memory.write(address, text)` writes the bytes of a string.

After the type of a field a record may say how a device holds it:

- `ro`: the device only gives it, and a write is a fault: `timer.count is read only`.
- `wo`: the device only takes it, and a read is a fault: `port.data is write only`.
- `w1c`: each 1 bit that a write gives clears that bit.
- `reset n`: the field holds `n` before the first write.

## Example

```assay
use memory

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    flags: u8 w1c reset 255
} little

let port = memory.at(uart, 268435456)
port.data = 65
port.flags = 15
print(port, port.status, port.flags)
```
