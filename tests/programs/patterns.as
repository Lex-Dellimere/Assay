`def and var take arrays, maps and objects apart`

def pair = [1, 2];
def [a, b] = pair;
assert(a == 1 && b == 2, "Expected the two items of an array");

def [head, ...rest] = [1, 2, 3, 4];
assert(head == 1 && str(rest) == "[2, 3, 4]", "Expected the first item and the others");
def [only, ...none] = ["x"];
assert(only == "x" && #none == 0, "Expected an empty array when no item is left");
def [...copy] = pair;
copy.push(3);
assert(#copy == 3 && #pair == 2, "Expected the others as an array of their own");
def [] = [];

def point = new nil { x: 3, y: 4 };
def { x, y } = point;
assert(x == 3 && y == 4, "Expected the properties of an object");
def { x: px, y: py } = ["x": 5, "y": 6, "z": 7];
assert(px == 5 && py == 6, "Expected the keys of a map under other names");
def { gone } = ["gone": nil];
assert(?gone, "Expected a key that holds nil to count as there");

def Shape = new nil { sides: 0, name: "shape" };
def { sides, name: kind } = new Shape { sides: 4 };
assert(sides == 4 && kind == "shape", "Expected a property of a trait");

def row = [7, new nil { name: "ann", tags: ["a", "b"] }, ["at": [8, 9]]];
def [first, { name, tags: [tag, ...more] }, { at: [col, line] }] = row;
assert(first == 7 && name == "ann" && tag == "a", "Expected patterns to nest");
assert(str(more) == "[\"b\"]" && col == 8 && line == 9, "Expected patterns to nest in a map");

var [low, high] = [1, 10], { step } = ["step": 2], plain = 0;
loop (nil; low < high; low += step) { plain += 1; }
assert(low == 11 && plain == 5, "Expected var to make names that can change");

var made = 0;
def make = fun () -> { made += 1; ret [made, made * 2, made * 3]; };
def [m1, m2, m3] = make();
assert(made == 1 && m1 + m2 + m3 == 6, "Expected the value to be evaluated once");

def [inc, dec] = [fun (v) -> v + 1, fun (v) -> v - 1];
assert(inc(dec(5)) == 5, "Expected functions from a pattern");
def [even, odd] = [
    fun (k) -> cond { k == 0: true, else: odd(k - 1) },
    fun (k) -> cond { k == 0: false, else: even(k - 1) }
];
assert(even(10) && !even(7), "Expected top level names of a pattern to see each other");

def vec2 = fun (v: array) -> #v == 2 && type(v[0]) == "number" && type(v[1]) == "number";
def norm = fun (v: vec2): num -> {
    def [dx, dy] = v;
    var { scale } = ["scale": 2];
    scale *= 2;
    ret (dx * dx + dy * dy) * scale;
};
check norm([1, 2]) == 20;
check fun (v: vec2) -> norm(v) >= 0;
assert(norm([3, 4]) == 100, "Expected patterns in a function");

def swap = fun (two) -> {
    def [left, right] = two;
    ret fun () -> [right, left];
};
assert(str(swap([1, 2])()) == "[2, 1]", "Expected a function to keep the names of a pattern");

var total = 0;
for (entry in [[1, ["w": 2]], [3, ["w": 4]]]) {
    def [base, { w }] = entry;
    total += base * w;
}
assert(total == 14, "Expected a pattern in each pass of a loop");
cond { total > 0: def [in_arm, ...others] = [total]; }
assert(in_arm == 14 && #others == 0, "Expected a pattern as the whole arm of a cond");

def tails = [];
for (i in 0..3000) {
    def [skip, ...tail] = [i, i + 1, "text \(i)"];
    tails.push(tail);
}
assert(tails[2999][0] == 3000 && tails[7][1] == "text 7", "Expected many arrays to survive");
