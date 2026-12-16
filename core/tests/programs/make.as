# bits made through a layout the fields its rules fix and its length fields are filled in

layout ipv4 big
    version    4               = 4
    ihl        4 of 4 bytes    >= 20 bytes
    tos        8
    length     16 of bytes     >= ihl
    id         16
    flags      3
    fragment   13 of 8 bytes
    ttl        8
    protocol   8
    checksum   16
    source     32
    target     32
    options    ihl - 20 bytes
    payload    length - ihl
    header = version..options

# a record with a length byte then that many bytes then a mark
layout record big
    kind       8    in 1..3
    size       8 of bytes
    data       size
    mark       8    = 0xff

# a status word as four bytes bit 0 of the first byte is the lowest
layout status little
    rx_ready   1
    tx_empty   1
    parity     2    <= 2
    reserved   4    = 0
    divisor    16   >= 1
    count      8

sum16(data) =
    where len(data) <= 65535 bytes
    where len(data) mod 16 = 0
    total = 0
    for word in data by 16 big
        total = total + word
    total = (total & 0xffff) + (total >> 16)
    total = (total & 0xffff) + (total >> 16)
    total ^ 0xffff

# a record around some bytes the size byte and the mark are filled in
frame(kind, data) =
    where kind >= 1 and kind <= 3
    where len(data) <= 255 bytes
    record(kind: kind, data: data)

# a name bound to made bits is a row of the layout so its fields are read with no test
twice(kind, data) =
    where kind >= 1 and kind <= 3
    where len(data) <= 255 bytes
    r = record(kind: kind, data: data)
    r.size + len(r.data)

# the four bytes of a status word
word(divisor, count) =
    where divisor >= 1 and divisor <= 0xffff
    where count >= 0 and count <= 255
    status(rx_ready: 0, tx_empty: 1, parity: 0, divisor: divisor, count: count)

# a packet with its checksum the version and both lengths are filled in
packet(ttl, source, target, body) =
    where ttl >= 0 and ttl <= 255
    where source >= 0 and source <= 0xffffffff
    where target >= 0 and target <= 0xffffffff
    where len(body) <= 1480 bytes
    h = ipv4(tos: 0, id: 0, flags: 2, fragment: 0, ttl: ttl, protocol: 17, checksum: 0,
             source: source, target: target, payload: body)
    ipv4(h, checksum: sum16(h.header) wrap 16)

# the same packet one hop on or no bits for a packet that is no good or has no hop left
hop(data) =
    where len(data) <= 1500 bytes
    table data
        ipv4(p) ->
            table p.ttl
                0 -> hex ""
                otherwise ->
                    next = ipv4(p, ttl: p.ttl - 1, checksum: 0)
                    ipv4(next, checksum: sum16(next.header) wrap 16)
        otherwise -> hex ""

good = hex "4500 0014 0000 4000 4011 b8c0 c0a8 0001 c0a8 00c7"
check packet(64, 192.168.0.1, 192.168.0.199, hex "") = good
print frame(2, hex "aabbcc"), frame(1, hex ""), twice(3, hex "aabbcc")
print word(12, 7), status(0, tx_empty: 1, divisor: 12, count: 7)
print packet(1, 10.0.0.1, 10.0.0.2, "hi")
print hop(good), len(hop(hex "4500 0014 0000 4000 0011 f8c0 c0a8 0001 c0a8 00c7")), len(hop(hex "00"))
