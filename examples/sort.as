# sorts numbers, then words by their length

let numbers = [5, 2, 9, 1, 7, 3]
print(numbers.sort().join(" "))

let words = "a quick brown fox jumps over the lazy dog".split()
words.sort(fn (a, b) { len(a) < len(b) })
print(words.join(" "))
