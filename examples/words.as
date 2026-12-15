# counts the words of a text and prints the most frequent ones

let text = "the cat saw the dog and the dog saw the cat run"

fn count_words(line: str) -> map {
    let seen = [:]
    for word in line.split() {
        seen[word] = (seen[word] ?? 0) + 1
    }
    return seen
}

check count_words("a b a")["a"] == 2
check all line: str -> len(count_words(line)) <= len(line.split())

let counts = count_words(text)
let by_count = counts.keys().sort(fn (a, b) { counts[a] > counts[b] })
for name in by_count.slice(0, 3) {
    print(name, counts[name])
}
