gauge1(k, b, n) =
    where k >= 0 and k <= 15
    where b > -1 and b < 256
    where n > -2 and n < 1001
    table
        k mod 1 * 15 = n >> (b >> (b clamp 0..62) wrap 5) and b wrap 12 <= k & n - 0xff and (~n clamp 1..0x1 <= (k + 288230376151711744) >> (20429 & -0b1111111111111111111111111111111 wrap 5) or (33554432 clamp 1..6) / (~b clamp 1..65536) <= n & (b | k)) -> b1 = (-65536 ^ k) * ~n
        - -n >= (n clamp 0..0x64) >> 0b101010 -> b1 = ~k wrap 31
        otherwise -> b1 = n
    table -33554432 ^ (0 + 0xfff) clamp 0..4
        0 -> (-26798 wrap 31) & (b1 wrap 4)

print gauge1(1, 0, 0)
