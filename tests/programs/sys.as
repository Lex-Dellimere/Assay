`the sys module reports facts about the machine and the process`

def sys = import "sys", fs = import "fs", os = import "os";

def whole = fun (x) -> type(x) == "number" && x == (x | 0);
def first_line = fun (path) -> fs.read(path).trim();

assert(whole(sys.cpus()) && sys.cpus() >= 1, "Expected at least one cpu");
def listed = fs.read("/proc/cpuinfo").split("\n").filter(fun (l) -> l.starts("processor"));
assert(sys.cpus() == #listed, "Expected one cpu for each processor line");
def memory = sys.memory();
assert(memory.keys().join(",") == "total,free", "Expected total and free");
assert(memory["total"] > 0 && memory["free"] > 0, "Expected memory");
assert(memory["free"] <= memory["total"], "Expected free to fit in total");
assert(memory["total"] % 1024 == 0, "Expected whole kilobytes");
assert(sys.host() == first_line("/proc/sys/kernel/hostname"), "Expected the host name");
assert(#sys.host() > 0, "Expected a host name");
assert(sys.os() == "linux", "Expected linux");
assert(sys.kernel() == first_line("/proc/sys/kernel/osrelease"), "Expected the kernel release");
assert(sys.arch() == "x86_64" || sys.arch() == "aarch64", "Expected a known machine");
assert(sys.arch() == os.run(["uname", "-m"])["out"].trim(), "Expected the machine of uname");
assert(sys.uptime() > 0 && sys.uptime() < 1e9, "Expected an uptime in seconds");
def load = sys.load();
assert(#load == 3 && load.all(fun (x) -> type(x) == "number" && x >= 0), "Expected three averages");
assert(whole(sys.pid()) && sys.pid() > 0, "Expected a process id");
assert(sys.pid() == num(fs.read("/proc/self/stat").split()[0]), "Expected the id of this process");
assert(sys.user() == os.run(["id", "-un"])["out"].trim(), "Expected the user name");
assert(sys.exe().ends("assay"), "Expected the interpreter path");
assert(fs.exists(sys.exe()) && sys.exe()[0] == '/', "Expected an absolute path that exists");

def disk = sys.disk("/");
assert(disk.keys().join(",") == "total,free", "Expected total and free");
assert(disk["total"] > 0 && disk["free"] >= 0, "Expected sizes");
assert(disk["free"] <= disk["total"], "Expected free to fit in total");
assert(sys.disk(".")["total"] > 0 && sys.disk("/tmp")["total"] > 0, "Expected other paths");
assert((try sys.disk("/no/such/path") catch (e) e.data) == "not_found", "Expected not_found");
assert((try sys.disk("") catch (e) e.data) == "not_found", "Expected not_found for empty text");
