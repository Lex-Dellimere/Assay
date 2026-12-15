`runs the term module with its input and output piped`

def term = import "term";

printf("tty ?\n", term.is_tty());
printf("size ?\n", try term.size() catch (e) e.data);
printf("raw ?\n", try term.raw(true) catch (e) e.data);
printf("style ?\n", term.style("text", "bold red on_blue") == "text");
printf("empty ?\n", term.style("text", "") == "text");
term.clear();
term.move(3, 4);
term.cursor(false);
term.cursor(true);
term.raw(false);
printf("keys");
loop (nil; true; nil) {
    def k = term.key();
    cond { ?k: { break; } }
    printf(" ?", k);
}
printf("\n");
