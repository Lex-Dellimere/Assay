# a device described as a record and read through a pointer into simulated memory
use bytes
use memory

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    control: u8,
    flags: u8 w1c reset 255
} little

let port = memory.at(uart, 268435456)
port.data = 65
port.control = 3
port.flags = 15

assert(port.status == 96, "Expected the reset value of a read only field")
assert(port.control == 3, "Expected a field to keep what was written")
assert(port.flags == 240, "Expected written ones to clear bits")
assert(
    bytes.hex_encode(memory.read(268435456, 4)) == "416003f0",
    "Expected the bytes of the record"
)
assert(memory.at(uart, 268435456) == port, "Expected one device at one address")
memory.write(268435458, "\t")
assert(port.control == 9, "Expected a write to the memory to show through the pointer")
