# the control word of a serial port as its datasheet draws it with bit 0 lowest
layout control little
    enable   1
    parity   2
    stop     1
    reserved 4
    divisor  16
    spare    8

# the word with a new divisor and every other field kept
set_divisor(word, d) =
    where word >= 0 and word <= 0xffffffff
    where d >= 1 and d <= 0xffff
    control(
        enable: control.enable(word),
        parity: control.parity(word),
        stop: control.stop(word),
        reserved: 0,
        divisor: d,
        spare: control.spare(word))

# true when the port is on and has a divisor
ready(word) =
    where word >= 0 and word <= 0xffffffff
    control.enable(word) = 1 and control.divisor(word) >= 1

print set_divisor(0x0000000b, 12), set_divisor(0xff00000b, 0xffff)
print ready(0x000c0b01), ready(0x000c0b00), ready(1), ready(0)
