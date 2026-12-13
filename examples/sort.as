`sorts numbers, then words by their length`

def numbers = [5, 2, 9, 1, 7, 3];
printf("?\n", numbers.sort().join(" "));

def words = "a quick brown fox jumps over the lazy dog".split();
words.sort(fun (a, b) -> #a < #b);
printf("?\n", words.join(" "));
