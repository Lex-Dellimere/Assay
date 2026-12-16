# maps keep their entries in the order they were added and take any value but nil as a key

let m = ["one": 1, "two": 2]
assert(len(m) == 2, "Expected two entries")
assert(m["one"] == 1 and m["two"] == 2, "Expected the values by key")
assert(m["three"] == nil, "Expected nil for a missing key")
m["three"] = 3
m["one"] = 10
assert(len(m) == 3 and m["one"] == 10, "Expected a new entry and a changed one")
assert(m.keys().join(",") == "one,two,three", "Expected keys in the order they were added")
assert(m.values().join(",") == "10,2,3", "Expected values in the same order")

let e = [:]
assert(len(e) == 0 and type(e) == "map", "Expected an empty map")
assert(str(e) == "[:]", "Expected the text of an empty map")
assert(str(["a": [1], 2: "b"]) == "[\"a\": [1], 2: \"b\"]", "Expected the text of a map")

let k = [1: "int", 1.5: "float", true: "yes", "1": "text"]
assert(k[1] == "int" and k[1.0] == "int", "Expected 1 and 1.0 to be one key")
assert(k[1.5] == "float" and k[true] == "yes" and k["1"] == "text", "Expected keys of each kind")
assert(k["" + "1"] == "text", "Expected a joined string to find a literal key")
let key = [1, 2]
k[key] = "array"
assert(k[key] == "array" and k[[1, 2]] == nil, "Expected an array to be a key by identity")
k[0] = "zero"
assert(k[-0] == "zero", "Expected 0 and -0 to be one key")

assert(m.has("two") and not m.has("four"), "Expected has to test for a key")
assert(m.remove("two") == 2 and len(m) == 2, "Expected remove to give the value it takes")
assert(m.remove("two") == nil, "Expected nil when the key is gone")
assert(m.keys().join(",") == "one,three", "Expected the other keys to keep their order")
m["two"] = 22
assert(m.keys().join(",") == "one,three,two", "Expected a key added again to go last")

let c = m.copy()
c["one"] = 0
assert(m["one"] == 10 and c["one"] == 0, "Expected a copy to change alone")
m.merge(["three": 33, "five": 5])
assert(m["three"] == 33 and m["five"] == 5 and len(m) == 4, "Expected merge to add and replace")
assert(len(m.clear()) == 0, "Expected clear to empty the map")

let big = [:]
for i in 0..5000 { big[i] = i * 2 }
for i in 0..5000 { when { i % 3 == 0 -> { big.remove(i) } } }
assert(len(big) == 3333, "Expected 3333 entries to stay")
assert(big[4] == 8 and big[3] == nil, "Expected lookups after many removals")
var total = 0
for i, v in big { total += v - i }
assert(total == 8331667, "Expected to visit every entry once")

let counts = [:]
for w in "the cat and the hat and the bat".split(" ") {
    counts[w] = (counts[w] ?? 0) + 1
}
assert(counts["the"] == 3 and counts["and"] == 2 and counts["cat"] == 1, "Expected word counts")
assert(counts.keys().join(" ") == "the cat and hat bat", "Expected first seen order")

# a map remembers its last find, and a collection must forget it: dead strings give up their ids
let seen = ["the": 1, "fox": 2]
var wrong = 0, seed = 7
for i in 0..300000 {
    seed = (seed * 69069 + 12345) % 2147483648
    let pick = (seed >> 8) % 3
    let made = when { pick == 0 -> "th" + "e", pick == 1 -> "fo" + "x", else -> "do" + "g" }
    let want = when { pick == 0 -> 1, pick == 1 -> 2, else -> nil }
    when { seen[made] != want -> { wrong += 1 } }
}
assert(wrong == 0, "Expected each key to find its own entry after collections")

let slots = ["a": 1, "b": 2]
assert(
    slots["a"] == 1 and slots.remove("a") == 1 and slots["a"] == nil,
    "Expected no find after remove"
)
slots["a"] = 5
assert(slots["a"] == 5 and slots.keys().join("") == "ba", "Expected the key to come back last")
slots["a"] += 1
slots.clear()
assert(slots["a"] == nil and len(slots) == 0, "Expected no find after clear")

let shrunk = ["a": 1, "b": 2, "c": 3, "d": 4, "e": 5, "f": 6, "g": 7, "h": 8]
shrunk.remove("a")
shrunk.remove("b")
let walked = []
for name, n in shrunk {
    walked.push(name)
    when { name == "c" -> { shrunk["z"] = 26 } }
}
assert(walked == ["c", "d", "e", "f", "g", "h", "z"], "Expected a rebuild to keep the place of a loop")
