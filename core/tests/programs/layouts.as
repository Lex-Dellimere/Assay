# a layout describes bits once, and a table row reads bits through it

# a register of a serial port, as a datasheet draws it: bit 0 is the lowest bit
layout status little
    rx_ready   1
    tx_empty   1
    parity     2    <= 2
    reserved   4    = 0
    divisor    16   >= 1
    count      8

# the header of a tcp segment, as its rfc draws it: the first bit is the highest
layout tcp big
    source     16
    target     16
    sequence   32
    ack        32
    offset     4 of 4 bytes   >= 20 bytes
    reserved   4              = 0
    flags      8
    window     16
    checksum   16
    urgent     16
    options    offset - 20 bytes
    body       len(this) - offset
    ports = source..target

# a record with a length byte, then that many bytes, then a mark
layout record big
    kind       8    in 1..3
    size       8 of bytes
    data       size
    mark       8    = 0xff

baud(reg) =
    where len(reg) = 32
    table reg
        status(s) -> 115200 / s.divisor
        otherwise -> 0

flag(segment) =
    where len(segment) <= 1500 bytes
    table segment
        tcp(t) -> t.flags & 0x12
        otherwise -> 0xff

port_sum(segment) =
    where len(segment) <= 1500 bytes
    table segment
        tcp(t) ->
            sum = 0
            for port in t.ports by 16 big
                sum = sum + port
            sum
        otherwise -> 0

size(run) =
    where len(run) <= 300 bytes
    table run
        record(r) -> len(r.data)
        otherwise -> 0 - 1

print baud(hex "02 0c 00 07"), baud(hex "02 00 00 07"), baud(hex "12 0c 00 07")
syn = hex "c000 0050 0000 0001 0000 0000 5002 ffff 0000 0000"
print flag(syn), port_sum(syn), flag(hex "c000 0050")
print size(hex "01 03 aabbcc ff"), size(hex "01 03 aabbcc 00"), size(hex "09 00 ff"), size(hex "02 00 ff")
