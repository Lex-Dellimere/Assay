`runs each benchmark in every language that is installed and prints the results as a page`

def os = import "os", time = import "time", fs = import "fs", math = import "math";

def tasks = [
    "start", "fib", "loop", "methods", "objects", "arrays", "maps", "strings", "sort", "closures"
];

def assay = "build/linux/release/assay";

`each language: its name, the command that runs a file, the file ending, a command for its version`
def languages = [
    ["Assay", [assay], "as", [assay, "-v"]],
    ["Lua", ["lua"], "lua", ["lua", "-v"]],
    ["Python", ["python3"], "py", ["python3", "--version"]],
    ["Ruby", ["ruby"], "rb", ["ruby", "--version"]],
    ["Perl", ["perl"], "pl", ["perl", "-e", "printf 'perl %vd', $^V"]],
    ["Node", ["node"], "js", ["node", "--version"]]
].map(fun (row) -> ["name": row[0], "run": row[1], "ext": row[2], "version": row[3]]);

def first_line = fun (text: str): str -> {
    def lines = text.trim().split("\n");
    ret cond { #lines == 0: "", else: lines[0].trim() };
};

check first_line("  a b \nc") == "a b";

`the version number of a language, or nil when its command is not installed`
def version_of = fun (lang: map) -> {
    def words = try first_line(os.run(lang["version"])["out"]).split() catch (e) [];
    def dotted = words.filter(fun (w) -> w.has("."));
    ret cond {
        #dotted == 0: nil,
        dotted[0].starts("v"): dotted[0].slice(1),
        else: dotted[0]
    };
};

`the best wall time in milliseconds of some runs of a command`
def best_time = fun (command: array, runs: int): num -> {
    var best = math.inf;
    for (i in 0..runs) {
        def started = time.clock();
        def result = os.run(command);
        def took = (time.clock() - started) * 1000;
        cond { result["status"] != 0: { error("the command failed: " + command.join(" ")); } }
        cond { took < best: { best = took; } }
    }
    ret best;
};

def rounded = fun (ms: num): num -> cond {
    ms < 10: math.round(ms * 100) / 100,
    else: math.round(ms)
};

check rounded(3.14159) == 3.14 && rounded(123.6) == 124;

`the comment at the top of a benchmark: its topic, then what it does`
def purpose = fun (task: str): array -> {
    def comment = first_line(fs.read("bench/" + task + ".as"));
    ret comment.slice(1, #comment - 1).split(": ");
};

`"a, b and c" for the items of a list`
def listed = fun (items: array): str -> cond {
    #items == 0: "none of them",
    #items == 1: str(items[0]),
    else: items.slice(0, #items - 1).join(", ") + " and " + str(items[#items - 1])
};

check listed(["a", "b", "c"]) == "a, b and c" && listed(["a"]) == "a";

`the words of a text in lines of at most width bytes, with an indent on each line but the first`
def wrapped = fun (text: str, width: int, indent: str): str -> {
    def lines = [];
    var line = "";
    for (word in text.split()) {
        cond {
            line == "": { line = word; },
            #line + 1 + #word > width: { lines.push(line); line = indent + word; },
            else: { line += " " + word; }
        }
    }
    ret lines.push(line).join("\n");
};

check wrapped("one two three", 7, "> ") == "one two\n> three";
check fun (text: str) -> wrapped(text, 10, "") == text.split().join(" ");

def capital = fun (text: str): str -> text.slice(0, 1).upper() + text.slice(1);

check capital("calls") == "Calls" && capital("") == "";

def name_of = fun (lang) -> lang["name"];

def installed = languages.filter(fun (lang) -> !?version_of(lang));
def results = [:];

printf("# Benchmarks\n\n");
printf("Ten programs, each written the same way in every language. The source is in\n");
printf("[`bench/`](../bench). Each program runs five times and the best wall time counts.\n");
printf("The start program runs fifty times. Assay runs its check pass in every run.\n\n");
printf("All times are in milliseconds.\n\n");
printf("Node compiles the code it runs most to machine code. Assay compiles the functions\n");
printf("that only compute with numbers, which the calls and arithmetic programs are made of.\n");
printf("The other four interpret their programs.\n\n");
printf("`assay bench/compare.as > docs/benchmarks.md` writes this page from the project\n");
printf("folder. It leaves out a language whose command is not installed.\n\n");
def processor = first_line(fs.read("/proc/cpuinfo").split("model name\t: ")[1]);
printf("The processor is an ?.\n\n", processor);
def versions = installed.map(fun (lang) -> lang["name"] + " " + version_of(lang));
printf("?\n", wrapped("The versions are " + listed(versions) + ".", 96, ""));

for (task in tasks) {
    def times = installed.map(fun (lang) -> {
        def command = lang["run"].concat(["bench/" + task + "." + lang["ext"]]);
        ret rounded(best_time(command, cond { task == "start": 50, else: 5 }));
    });
    results[task] = times;
    def about = purpose(task);
    printf("\n## ?\n\n?.\n\n", capital(about[0]), capital(about[1]));
    printf("```mermaid\nxychart-beta\n    x-axis [?]\n", installed.map(name_of).join(", "));
    printf("    y-axis \"milliseconds\"\n    bar [?]\n```\n\n", times.join(", "));
    def parts = [];
    for (i, lang in installed) { parts.push(fmt("? ?", lang["name"], times[i])); }
    printf("?.\n", parts.join(", "));
}

printf("\n## Assay against each language\n\n");
for (i, lang in installed) {
    cond { i == 0: { continue; } }
    def topic = fun (task) -> purpose(task)[0];
    def beats = fun (a, b) -> tasks.filter(fun (task) -> results[task][a] < results[task][b]);
    def wins = beats(0, i).map(topic), losses = beats(i, 0).map(topic);
    def ties = tasks.filter(fun (task) -> results[task][0] == results[task][i]).map(topic);
    def name = lang["name"];
    def said = [cond {
        #wins == #tasks: fmt("Assay is faster than ? in every program.", name),
        #wins == 0: fmt("? is faster than Assay in every program.", name),
        else: fmt("Assay is faster than ? in ? of ?: ?.", name, #wins, #tasks, listed(wins))
    }];
    cond {
        #wins > 0 && #losses > 0: { said.push(fmt("? is faster in ?.", name, listed(losses))); }
    }
    cond { #ties > 0: { said.push(fmt("The two take the same time in ?.", listed(ties))); } }
    printf("- ?\n", wrapped(said.join(" "), 96, "  "));
}
