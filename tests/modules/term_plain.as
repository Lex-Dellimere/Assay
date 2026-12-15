# runs the term module with its input and output piped

let io = import "io", term = import "term"

print("tty {term.is_tty()}")
print("size {try term.size() catch e { e.data }}")
print("raw {try term.raw(true) catch e { e.data }}")
print("style {term.style("text", "bold red on_blue") == "text"}")
print("empty {term.style("text", "") == "text"}")
term.clear()
term.move(3, 4)
term.cursor(false)
term.cursor(true)
term.raw(false)
io.write("keys")
for {
    let k = term.key()
    when { k == nil -> { break } }
    io.write(" ", k)
}
print()
