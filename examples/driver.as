# a uart driver: the registers are a record placed at an address of simulated memory
use memory

type uart = {
    data: u8 wo,
    status: u8 ro reset 96,
    control: u8 reset 0,
    flags: u8 w1c reset 255
} little

let base = 0x40000000
let port = memory.at(uart, base)

fn send(text: str) -> int {
    var sent = 0
    for byte in text {
        when { port.status & 32 == 0 -> { error("the transmitter is full", "busy") } }
        port.data = byte
        sent += 1
    }
    return sent
}

port.control = 1
print("status", port.status, "control", port.control, "flags", port.flags)
print("sent", send("hi"), "bytes, the last one is", memory.read(base, 1))
port.flags = 15
print("flags after clearing the low four bits", port.flags)
