# the sys module reports facts about the machine and the process

let sys = import "sys", fs = import "fs", os = import "os"

fn whole(x: any) -> bool { type(x) == "number" and x == (x | 0) }
fn first_line(path: str) -> str { fs.read(path).trim() }

assert(whole(sys.cpus()) and sys.cpus() >= 1, "Expected at least one cpu")
let listed = fs.read("/proc/cpuinfo").split("\n").filter(fn (l) { l.starts("processor") })
assert(sys.cpus() == len(listed), "Expected one cpu for each processor line")
let memory = sys.memory()
assert(memory.keys().join(",") == "total,free", "Expected total and free")
assert(memory["total"] > 0 and memory["free"] > 0, "Expected memory")
assert(memory["free"] <= memory["total"], "Expected free to fit in total")
assert(memory["total"] % 1024 == 0, "Expected whole kilobytes")
assert(sys.host() == first_line("/proc/sys/kernel/hostname"), "Expected the host name")
assert(len(sys.host()) > 0, "Expected a host name")
assert(sys.os() == "linux", "Expected linux")
assert(sys.kernel() == first_line("/proc/sys/kernel/osrelease"), "Expected the kernel release")
assert(sys.arch() == "x86_64" or sys.arch() == "aarch64", "Expected a known machine")
assert(sys.arch() == os.run(["uname", "-m"])["out"].trim(), "Expected the machine of uname")
assert(sys.uptime() > 0 and sys.uptime() < 1e9, "Expected an uptime in seconds")
let load = sys.load()
assert(
    len(load) == 3 and load.all(fn (x) { type(x) == "number" and x >= 0 }),
    "Expected three averages"
)
assert(whole(sys.pid()) and sys.pid() > 0, "Expected a process id")
assert(sys.pid() == num(fs.read("/proc/self/stat").split()[0]), "Expected the id of this process")
assert(sys.user() == os.run(["id", "-un"])["out"].trim(), "Expected the user name")
assert(sys.exe().ends("assay"), "Expected the interpreter path")
assert(fs.exists(sys.exe()) and sys.exe()[0] == '/', "Expected an absolute path that exists")

let disk = sys.disk("/")
assert(disk.keys().join(",") == "total,free", "Expected total and free")
assert(disk["total"] > 0 and disk["free"] >= 0, "Expected sizes")
assert(disk["free"] <= disk["total"], "Expected free to fit in total")
assert(sys.disk(".")["total"] > 0 and sys.disk("/tmp")["total"] > 0, "Expected other paths")
assert(try sys.disk("/no/such/path") catch e { e.data } == "not_found", "Expected not_found")
assert(try sys.disk("") catch e { e.data } == "not_found", "Expected not_found for empty text")
