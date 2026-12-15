# a checksum of bytes in fixed code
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

fixed fn mean(a: num, b: num) -> num { (a + b) / 2 }

fixed fn level(n: int) -> kind where n >= 0 { when { n > 3 -> 3, else -> n } }

let limit = 10
var total = 0
for i in 0..limit {
    total = crc8(total, i)
}
print("crc", total, mean(1, 2.5), level(7), 0.1 + 0.2, total > 100)
print("done {total} and {mean(3, 4)}")
