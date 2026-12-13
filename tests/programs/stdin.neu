`reads the lines of standard input, then the rest`

def io = import "io";

assert(io.read_line() == "first", "Expected the first line");
assert(io.read_line() == "", "Expected an empty line");
assert(io.read_all() == "rest\nof it", "Expected what is left");
assert(?io.read_line(), "Expected nil at the end");
io.write("stdin ok\n");
