# fixed functions allocate nothing, so assay build makes a native program of this file
type level = u8

fixed fn crc8(crc: u8, byte: u8) -> u8 {
    var c = crc ^ byte
    for bit in 0..8 {
        c = when {
            c & 128 != 0 -> u8.wrap((c << 1) ^ 7)
            else -> u8.wrap(c << 1)
        }
    }
    return c
}

fixed fn saturate(a: level, b: level) -> level {
    when {
        a + b > 255 -> 255
        else -> a + b
    }
}

var sum = 0
for byte in 49..58 {
    sum = crc8(sum, byte)
}
print("crc8 of the digits 1 to 9 is", sum)
print("200 + 100 saturates at", saturate(200, 100))
