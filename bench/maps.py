def run():
    line = "the quick brown fox jumps over the lazy dog and the cat sat on the mat in rain"
    counts = {}
    for i in range(40000):
        for word in line.split(" "):
            counts[word] = counts.get(word, 0) + 1
    return counts["the"]
print(run())
