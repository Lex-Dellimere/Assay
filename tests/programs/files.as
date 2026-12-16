# the fs module reads, writes, lists and removes files
use fs
use env
use io
use string

let root = (env.get("MBUILD_TEST_TMP") ?? "/tmp") + "/assay_files"
let file = root + "/note.txt"

fs.make_dir(root + "/inner/deep")
assert(fs.is_dir(root) and fs.is_dir(root + "/inner/deep"), "Expected the folders to exist")
fs.make_dir(root)

fs.write(file, "one\ntwo\r\n")
assert(fs.read(file) == "one\ntwo\r\n", "Expected to read what was written")
fs.append(file, "three")
assert(fs.lines(file).join("|") == "one|two|three", "Expected lines without their line breaks")
fs.write(file, "short")
assert(fs.read(file) == "short", "Expected write to replace the file")
assert(
    fs.exists(file) and not fs.is_dir(file) and not fs.exists(root + "/none"),
    "Expected exists"
)

fs.write(root + "/b.txt", "")
fs.write(root + "/a.txt", "")
assert(fs.list(root).join(",") == "a.txt,b.txt,inner,note.txt", "Expected the names in order")
assert(
    len(fs.read(root + "/a.txt")) == 0 and len(fs.lines(root + "/a.txt")) == 0,
    "Expected an empty file"
)

fs.rename(root + "/a.txt", root + "/c.txt")
assert(fs.exists(root + "/c.txt") and not fs.exists(root + "/a.txt"), "Expected the file to move")

let bytes = string.from_bytes([0, 255, 10, 13])
fs.write(root + "/raw.bin", bytes)
assert(fs.read(root + "/raw.bin") == bytes, "Expected every byte to come back")

let missing = try fs.read(root + "/none") catch e { e }
assert(missing.data == "not_found", "Expected not_found for a missing file")
assert(
    missing.message.starts("fs.read: '") and missing.message.ends("' was not found"),
    "Expected why"
)
assert(try fs.list(file) catch e { e.data } == "not_found", "Expected a file not to list")
assert(try fs.remove(root) catch e { e.data } == "exists", "Expected a full folder to stay")
assert(try fs.write(root, "x") catch e { e.data } == "io", "Expected a folder not to be written")

let holed = root + "/a" + string.from_bytes([0]) + "b"
assert(try fs.read(holed) catch e { e.data } == "io", "Expected a path with a NUL byte to fail")
assert(not fs.exists(holed), "Expected no file for a path with a NUL byte")

for name in ["note.txt", "b.txt", "c.txt", "raw.bin", "inner/deep", "inner"] {
    fs.remove(root + "/" + name)
}
fs.remove(root)
assert(not fs.exists(root), "Expected everything to be removed")

assert(io.read_line() == nil, "Expected nil when the input has ended")
assert(io.read_all() == "", "Expected no more input")
io.write()
