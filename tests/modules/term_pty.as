`runs the term module on a terminal and ends in the way that its argument names`

def term = import "term", os = import "os";

def say = fun (text) -> printf("?\r\n", text);

term.raw(true);
term.cursor(false);
say(fmt("tty ?", term.is_tty()));
say(fmt("size ?", term.size()));
say(fmt("style ?", term.style("hi", "bold green on_white")));
term.move(2, 5);
say("ready");
def mode = os.args()[0];
cond {
    mode == "fault": { term.style("x", "nope"); },
    mode == "exit": { os.exit(3); },
    else: {
        loop (nil; true; nil) {
            def k = term.key();
            cond { ?k || k == "q": { break; } }
            say("key " + k);
        }
    }
}
say("end");
