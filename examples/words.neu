`counts the words of a text and prints the most frequent ones`

def text = "the cat saw the dog and the dog saw the cat run";

def count_words = fun (line: str): map -> {
    def seen = [:];
    for (word in line.split()) {
        seen[word] = (seen[word] ?? 0) + 1;
    }
    ret seen;
};

check count_words("a b a")["a"] == 2;
check fun (line: str) -> #count_words(line) <= #line.split();

def counts = count_words(text);
def by_count = counts.keys().sort(fun (a, b) -> counts[a] > counts[b]);
for (name in by_count.slice(0, 3)) {
    printf("? ?\n", name, counts[name]);
}
