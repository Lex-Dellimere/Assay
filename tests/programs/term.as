`the term module with piped input and output, and on a terminal made by script`

def term = import "term", sys = import "sys", os = import "os", fs = import "fs";

def run = fun (file, input, args = []) -> os.run([sys.exe(), file].concat(args), input);

def keys = "a\x1b[A\x1b[B\x1b[C\x1b[D\x1b[H\x1b[F\x1b[3~\x1b[5~\x1b[6~\x1b[1~\x1b[4~"
    + "\x1bOP\x1bOQ\x1b[24~\x1b[1;5A\x1b[11~\x1b[17~\x1bOH\r\n\t \x7f\x08\x01\x1a\xc3\xa9"
    + "\xe2\x82\xac\xf0\x9f\x98\x80Z\x1b[Z\x1b[99~\x1b";
def names = "a up down right left home end delete page_up page_down home end f1 f2 f12 up f1 f6"
    + " home enter enter tab space backspace backspace ctrl-a ctrl-z \xc3\xa9 \xe2\x82\xac"
    + " \xf0\x9f\x98\x80 Z tab escape";

def plain = run("tests/modules/term_plain.as", keys);
assert(plain["status"] == 0, "Expected the piped run to end well: " + plain["err"]);
def lines = plain["out"].split("\n");
assert(lines[0] == "tty false", "Expected piped output not to be a terminal");
assert(lines[1] == "size not_tty", "Expected size to fail with no terminal");
assert(lines[2] == "raw not_tty", "Expected raw to fail with no terminal");
assert(lines[3] == "style true" && lines[4] == "empty true", "Expected text without a terminal");
assert(lines[5] == "keys " + names, "Expected key names, got " + lines[5]);
assert(#lines == 7 && lines[6] == "", "Expected nothing written by clear, move and cursor");
def child = "tests/modules/term_plain.as";
assert(run(child, "")["out"].ends("keys\n"), "Expected no keys from no input");
assert(run(child, "\x1b")["out"].ends("keys escape\n"), "Expected a lone escape");

def script = "/usr/bin/script";
def on_terminal = fun (mode, input) -> {
    def program = sys.exe() + " tests/modules/term_pty.as " + mode;
    def command = "stty rows 24 cols 80; " + program + "; stty -a";
    def wait = cond { #input > 0: 1, else: 0 };
    def shell = fmt("(sleep ?; printf '?') | ? -qec '?' /dev/null", wait, input, script, command);
    ret os.run(["sh", "-c", shell])["out"];
};
def restored = fun (text) -> text.has(" icanon") && text.has(" echo ") && !text.has("-icanon");

cond {
    fs.exists(script): {
        def shown = on_terminal("keys", "ab\\033[B\\033OPq");
        assert(shown.has("tty true\r\n"), "Expected a terminal: " + shown);
        assert(shown.has("size [\"rows\": 24, \"cols\": 80]\r\n"), "Expected a size: " + shown);
        assert(shown.has("\x1b[1;32;47mhi\x1b[0m\r\n"), "Expected a styled text");
        assert(shown.has("\x1b[?25l"), "Expected the cursor to hide");
        assert(shown.has("\x1b[2;5Hready\r\n"), "Expected the cursor to move");
        assert(shown.has("key a\r\nkey b\r\nkey down\r\nkey f1\r\n"), "Expected keys");
        assert(shown.has("end\r\n"), "Expected the program to reach its end");
        assert(shown.has("\x1b[?25h"), "Expected the cursor back");
        assert(restored(shown), "Expected the terminal to be restored after the program ended");
        assert(restored(on_terminal("fault", "")), "Expected a restored terminal after a fault");
        assert(restored(on_terminal("exit", "")), "Expected a restored terminal after os.exit");
        assert(on_terminal("exit", "").has("\x1b[?25h"), "Expected the cursor back after os.exit");
    }
}
