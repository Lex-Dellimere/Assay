# reads the lines of standard input, then the rest
use io
use string

assert(io.read_line() == "first", "Expected the first line")
assert(io.read_line() == "", "Expected an empty line")
assert(
    io.read_line() == string.from_bytes([0, 120]),
    "Expected a line that holds a NUL byte"
)
assert(io.read_all() == "rest\nof it", "Expected what is left")
assert(io.read_line() == nil, "Expected nil at the end")
io.write("stdin ok\n")
io.flush()
