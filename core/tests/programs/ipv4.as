# the header of the internet protocol, version 4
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

sum16(data) =
    where len(data) <= 65535 bytes
    where len(data) mod 16 = 0
    total = 0
    for word in data by 16 big
        total = total + word
    total = (total & 0xffff) + (total >> 16)
    total = (total & 0xffff) + (total >> 16)
    total ^ 0xffff

# the count of hops a packet has left, or 0 for bytes that are no good packet
hops(packet) =
    where len(packet) <= 1500 bytes
    table packet
        ipv4(p) ->
            table sum16(p.header)
                0         -> p.ttl
                otherwise -> 0
        otherwise -> 0

good = hex "4500 0014 0000 4000 4011 b8c0 c0a8 0001 c0a8 00c7"
print hops(good)
bad = hex "4400 0014 0000 4000 4011 b8c0 c0a8 0001 c0a8 00c7"
print hops(bad)
