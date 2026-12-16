# runs each benchmark in every language that is installed and prints the results as a page
use os
use time
use fs
use math

let tasks = [
    "start",
    "fib",
    "loop",
    "methods",
    "objects",
    "arrays",
    "maps",
    "strings",
    "sort",
    "closures"
]

let assay = "build/linux/release/assay"
when { not fs.exists(assay) -> { error(assay + " is missing, run mbuild build -r first") } }

# each language: its name, the command that runs a file, the file ending, a command for its version
let languages = [
    ["Assay", [assay], "as", [assay, "-v"]],
    ["Lua", ["lua"], "lua", ["lua", "-v"]],
    ["Python", ["python3"], "py", ["python3", "--version"]],
    ["Ruby", ["ruby"], "rb", ["ruby", "--version"]],
    ["Perl", ["perl"], "pl", ["perl", "-e", "printf 'perl %vd', $^V"]],
    ["Node", ["node"], "js", ["node", "--version"]]
].map(fn (row) { ["name": row[0], "run": row[1], "ext": row[2], "version": row[3]] })

fn first_line(text: str) -> str {
    let lines = text.trim().split("\n")
    return when { len(lines) == 0 -> "", else -> lines[0].trim() }
}

check first_line("  a b \nc") == "a b"

# the version number of a language, or nil when its command is not installed
fn version_of(lang: map) -> str? {
    let words = try first_line(os.run(lang["version"])["out"]).split() catch e { [] }
    let dotted = words.filter(fn (w) { w.has(".") })
    return when {
        len(dotted) == 0 -> nil
        dotted[0].starts("v") -> dotted[0].slice(1)
        else -> dotted[0]
    }
}

# the best wall time in milliseconds of some runs of a command
fn best_time(command: array, runs: int) -> num {
    var best = math.inf
    for i in 0..runs {
        let started = time.mono_ns()
        let result = os.run(command)
        let took = time.since_ns(started) / 1000000
        when { result["status"] != 0 -> { error("the command failed: " + command.join(" ")) } }
        when { took < best -> { best = took } }
    }
    return best
}

fn rounded(ms: num) -> num {
    when {
        ms < 10 -> math.round(ms * 100) / 100
        else -> math.round(ms)
    }
}

check rounded(3.14159) == 3.14 and rounded(123.6) == 124

# the comment at the top of a benchmark: its topic, then what it does
fn purpose(task: str) -> array {
    let comment = first_line(fs.read("bench/" + task + ".as"))
    return comment.slice(1, len(comment) - 1).split(": ")
}

# "a, b and c" for the items of a list
fn listed(items: array) -> str {
    when {
        len(items) == 0 -> "none of them"
        len(items) == 1 -> str(items[0])
        else -> items.slice(0, len(items) - 1).join(", ") + " and " + str(items[len(items) - 1])
    }
}

check listed(["a", "b", "c"]) == "a, b and c" and listed(["a"]) == "a"

# the words of a text in lines of at most width bytes, with an indent on each line but the first
fn wrapped(text: str, width: int, indent: str) -> str {
    let lines = []
    var line = ""
    for word in text.split() {
        when {
            line == "" -> { line = word }
            len(line) + 1 + len(word) > width -> { lines.push(line); line = indent + word }
            else -> { line += " " + word }
        }
    }
    return lines.push(line).join("\n")
}

check wrapped("one two three", 7, "> ") == "one two\n> three"
check all text: str -> wrapped(text, 10, "") == text.split().join(" ")

fn capital(text: str) -> str { text.slice(0, 1).upper() + text.slice(1) }

check capital("calls") == "Calls" and capital("") == ""

fn name_of(lang: map) -> str { lang["name"] ?? "" }

let installed = languages.filter(fn (lang) { version_of(lang) != nil })
let results = [:]

print("# Benchmarks\n")
print("Ten programs, each written the same way in every language. The source is in")
print("[`bench/`](../bench). Each program runs five times and the best wall time counts.")
print("The start program runs fifty times. Assay runs its check pass in every run.\n")
print("All times are in milliseconds.\n")
print("Node compiles the code it runs most to machine code. Assay compiles the functions")
print("that only compute with numbers, which the calls and arithmetic programs are made of.")
print("The other four interpret their programs.\n")
print("`assay bench/compare.as > docs/benchmarks.md` writes this page from the project")
print("folder. It leaves out a language whose command is not installed.\n")
let processor = first_line(fs.read("/proc/cpuinfo").split("model name\t: ")[1])
print("The processor is an {processor}.\n")
let versions = installed.map(fn (lang) { lang["name"] + " " + version_of(lang) })
print(wrapped("The versions are " + listed(versions) + ".", 96, ""))

for task in tasks {
    let times = installed.map(fn (lang) {
        let command = lang["run"].concat(["bench/" + task + "." + lang["ext"]])
        return rounded(best_time(command, when { task == "start" -> 50, else -> 5 }))
    })
    results[task] = times
    let about = purpose(task)
    print("\n## {capital(about[0])}\n\n{capital(about[1])}.\n")
    print("```mermaid\nxychart-beta\n    x-axis [{installed.map(name_of).join(", ")}]")
    print("    y-axis \"milliseconds\"\n    bar [{times.join(", ")}]\n```\n")
    let parts = []
    for i, lang in installed { parts.push("{lang["name"]} {times[i]}") }
    print("{parts.join(", ")}.")
}

print("\n## Assay against each language\n")
for i, lang in installed {
    when { i == 0 -> { continue } }
    fn topic(task) { purpose(task)[0] }
    fn beats(a, b) { tasks.filter(fn (task) { results[task][a] < results[task][b] }) }
    let wins = beats(0, i).map(topic), losses = beats(i, 0).map(topic)
    let ties = tasks.filter(fn (task) { results[task][0] == results[task][i] }).map(topic)
    let name = lang["name"]
    let said = [when {
        len(wins) == len(tasks) -> "Assay is faster than {name} in every program."
        len(wins) == 0 -> "{name} is faster than Assay in every program."
        else -> "Assay is faster than {name} in {len(wins)} of {len(tasks)}: {listed(wins)}."
    }]
    when {
        len(wins) > 0 and len(losses) > 0 -> {
            said.push("{name} is faster in {listed(losses)}.")
        }
    }
    when { len(ties) > 0 -> { said.push("The two take the same time in {listed(ties)}.") } }
    print("- {wrapped(said.join(" "), 96, "  ")}")
}
