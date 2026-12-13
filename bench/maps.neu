`maps: count the words of a line forty thousand times`

def run = fun () -> {
    def line = "the quick brown fox jumps over the lazy dog and the cat sat on the mat in rain";
    def counts = [:];
    for (i in 0..40000) {
        for (word in line.split(" ")) {
            counts[word] = (counts[word] ?? 0) + 1;
        }
    }
    ret counts["the"];
};

printf("?\n", run());
