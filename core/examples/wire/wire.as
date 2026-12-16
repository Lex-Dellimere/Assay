# four layouts a mettle program reads and makes through the module written from this file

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

layout record big
    kind       8    in 1..3
    size       8 of bytes
    data       size
    mark       8    = 0xff

layout status little
    rx_ready   1
    tx_empty   1
    parity     2    <= 2
    reserved   4    = 0
    divisor    16   >= 1
    count      8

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
