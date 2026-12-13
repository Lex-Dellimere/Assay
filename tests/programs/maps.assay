`maps keep their entries in the order they were added and take any value but nil as a key`

def m = ["one": 1, "two": 2];
assert(#m == 2, "Expected two entries");
assert(m["one"] == 1 && m["two"] == 2, "Expected the values by key");
assert(?m["three"], "Expected nil for a missing key");
m["three"] = 3;
m["one"] = 10;
assert(#m == 3 && m["one"] == 10, "Expected a new entry and a changed one");
assert(m.keys().join(",") == "one,two,three", "Expected keys in the order they were added");
assert(m.values().join(",") == "10,2,3", "Expected values in the same order");

def e = [:];
assert(#e == 0 && type(e) == "map", "Expected an empty map");
assert(str(e) == "[:]", "Expected the text of an empty map");
assert(str(["a": [1], 2: "b"]) == "[\"a\": [1], 2: \"b\"]", "Expected the text of a map");

def k = [1: "int", 1.5: "float", true: "yes", "1": "text"];
assert(k[1] == "int" && k[1.0] == "int", "Expected 1 and 1.0 to be one key");
assert(k[1.5] == "float" && k[true] == "yes" && k["1"] == "text", "Expected keys of each kind");
assert(k["" + "1"] == "text", "Expected a joined string to find a literal key");
def key = [1, 2];
k[key] = "array";
assert(k[key] == "array" && ?k[[1, 2]], "Expected an array to be a key by identity");
k[0] = "zero";
assert(k[-0] == "zero", "Expected 0 and -0 to be one key");

assert(m.has("two") && !m.has("four"), "Expected has to test for a key");
assert(m.remove("two") == 2 && #m == 2, "Expected remove to give the value it takes");
assert(?m.remove("two"), "Expected nil when the key is gone");
assert(m.keys().join(",") == "one,three", "Expected the other keys to keep their order");
m["two"] = 22;
assert(m.keys().join(",") == "one,three,two", "Expected a key added again to go last");

def c = m.copy();
c["one"] = 0;
assert(m["one"] == 10 && c["one"] == 0, "Expected a copy to change alone");
m.merge(["three": 33, "five": 5]);
assert(m["three"] == 33 && m["five"] == 5 && #m == 4, "Expected merge to add and replace");
assert(#m.clear() == 0, "Expected clear to empty the map");

def big = [:];
for (i in 0..5000) { big[i] = i * 2; }
for (i in 0..5000) { cond { i % 3 == 0: { big.remove(i); } } }
assert(#big == 3333, "Expected 3333 entries to stay");
assert(big[4] == 8 && ?big[3], "Expected lookups after many removals");
var total = 0;
for (i, v in big) { total += v - i; }
assert(total == 8331667, "Expected to visit every entry once");

def counts = [:];
for (w in "the cat and the hat and the bat".split(" ")) {
    counts[w] = (counts[w] ?? 0) + 1;
}
assert(counts["the"] == 3 && counts["and"] == 2 && counts["cat"] == 1, "Expected word counts");
assert(counts.keys().join(" ") == "the cat and hat bat", "Expected first seen order");

`a map remembers its last find, and a collection must forget it: dead strings give up their ids`
def seen = ["the": 1, "fox": 2];
var wrong = 0, seed = 7;
for (i in 0..300000) {
    seed = (seed * 69069 + 12345) % 2147483648;
    def pick = (seed >> 8) % 3;
    def made = cond { pick == 0: "th" + "e", pick == 1: "fo" + "x", else: "do" + "g" };
    def want = cond { pick == 0: 1, pick == 1: 2, else: nil };
    cond { seen[made] != want: { wrong += 1; } }
}
assert(wrong == 0, "Expected each key to find its own entry after collections");

def slots = ["a": 1, "b": 2];
assert(slots["a"] == 1 && slots.remove("a") == 1 && ?slots["a"], "Expected no find after remove");
slots["a"] = 5;
assert(slots["a"] == 5 && slots.keys().join("") == "ba", "Expected the key to come back last");
slots["a"] += 1;
slots.clear();
assert(?slots["a"] && #slots == 0, "Expected no find after clear");
