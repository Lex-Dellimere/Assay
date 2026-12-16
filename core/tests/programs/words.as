# a layout read from one number as a driver reads a register word

# the status word of a serial port as its datasheet draws it bit 0 is the lowest bit
layout status little
    rx_ready   1
    tx_empty   1
    parity     2    <= 2
    reserved   4    = 0
    divisor    16   >= 1
    count      8

# the first word of a frame as its rfc draws it the first field is the highest
layout head big
    version    4               = 2
    kind       4               in 1..3
    size       8 of 4 bytes    >= 4 bytes
    tag        16

baud(word) =
    where word >= 0 and word <= 0xffffffff
    table word
        status(s) -> 115200 / s.divisor
        otherwise -> 0

# a number of any size is read and the row fits when the number is a word of the layout
loose(word) =
    where word >= -5 and word <= 0x1_0000_0000_0000
    table word
        status(s) -> s.count + s.tx_empty
        otherwise -> 0 - 1

body(word) =
    where word >= 0 and word <= 0xffffffff
    table word
        head(h) -> h.size - 4 bytes + h.kind
        otherwise -> 0

print baud(0x07000c02), baud(0x07000002), baud(0x07000c12), baud(0x07000c0e)
print loose(0x07000c02), loose(-1), loose(0x1_0700_0c02), loose(0xff00_0100)
print body(0x2103abcd), body(0x3103abcd), body(0x2403abcd), body(0x2100abcd), body(0x23ffabcd)
