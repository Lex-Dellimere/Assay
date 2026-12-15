# fixed functions run in the interpreter as any function does
type kind = u8 where it < 4

fixed fn crc8(crc: u8, byte: u8) -> u8 {
    var c = crc ^ byte
    for i in 0..8 {
        c = when {
            c & 128 != 0 -> u8.wrap((c << 1) ^ 7)
            else -> u8.wrap(c << 1)
        }
    }
    return c
}

fixed fn level(n: int) -> kind where n >= 0 { when { n > 3 -> 3, else -> n } }

var total = 0
for i in 0..10 {
    total = crc8(total, i)
}
assert(total == 133, "Expected the crc of 0 to 9")
assert(level(7) == 3 and level(2) == 2, "Expected levels")
