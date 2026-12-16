# the checksum of the internet protocols
sum16(data) =
    where len(data) <= 65535 bytes
    where len(data) mod 16 = 0
    total = 0
    for word in data by 16 big
        total = total + word
    total = (total & 0xffff) + (total >> 16)
    total = (total & 0xffff) + (total >> 16)
    total ^ 0xffff

header = hex "4500 0073 0000 4000 4011 0000 c0a8 0001 c0a8 00c7"
check sum16(header) = 0xb861
print sum16(header)
