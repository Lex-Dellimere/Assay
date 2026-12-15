# runs the term module on a terminal and ends in the way that its argument names

let term = import "term", os = import "os"

fn say(text: str) -> nil { print("{text}\r") }

term.raw(true)
term.cursor(false)
say("tty {term.is_tty()}")
say("size {term.size()}")
say("style {term.style("hi", "bold green on_white")}")
term.move(2, 5)
say("ready")
let mode = os.args()[0]
when {
    mode == "fault" -> { term.style("x", "nope") }
    mode == "exit" -> { os.exit(3) }
    else -> {
        for {
            let k = term.key()
            when { k == nil or k == "q" -> { break } }
            say("key " + k)
        }
    }
}
say("end")
