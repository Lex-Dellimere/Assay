# the os module runs programs and refuses what it cannot pass on
use os
use string

let echoed = os.run(["echo", "a b", "'c'"])
assert(echoed["status"] == 0 and echoed["out"] == "a b 'c'\n", "Expected the arguments whole")
assert(echoed["err"] == "", "Expected no error output")

let sorted = os.run(["sort"], "pear\napple\n")
assert(sorted["out"] == "apple\npear\n", "Expected the input to reach the program")
assert(os.run(["sh", "-c", "exit 3"])["status"] == 3, "Expected the exit status")
assert(os.run(["sh", "-c", "kill -9 $$"])["status"] == 137, "Expected 128 plus the signal")
assert(os.run(["sh", "-c", "echo oops >&2"])["err"] == "oops\n", "Expected error output")

let nul = string.from_bytes([97, 0, 98])
let refused = try os.run(["echo", nul]) catch e { e }
assert(refused.data == "io", "Expected a failure for an argument with a NUL byte")
assert(refused.message.ends("item 1 of the command holds a NUL byte"), "Expected why")
assert(try os.run([nul]) catch e { e.data } == "io", "Expected a failure for the program too")
assert(try os.run(["no-such-program"]) catch e { e.data } == "not_found", "Expected not_found")
assert(os.run(["cat"], nul)["out"] == nul, "Expected a NUL byte in the input to pass")
