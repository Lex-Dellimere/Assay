# a transfer to the same account changes the total of the book

type cents = int where it >= 0
type book = [str: cents]

fn total(b: book) -> int {
    var sum = 0
    for name in b { sum += b[name] }
    return sum
}

fn transfer(b: book, from: str, to: str, n: cents) -> book
    where n > 0 and b[from] != nil and b[to] != nil and b[from] >= n
    gives r: total(r) == total(b)
{
    let out = b.copy()
    out[from] = b[from] - n
    out[to] = b[to] + n
    out
}

print(total(transfer(["a": 1, "b": 0], "a", "b", 1)))
