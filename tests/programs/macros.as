# a macro runs at load on the text of its arguments and its text takes the place of the call
use mods.code

macro shown(e) { "[\"{e}\", {e}]" }

macro getters(kind, names) {
    var out = ""
    for name in names.split(" ") {
        out = out + "fn {kind}_{name}(v: {kind}) -> num \{ v.{name} }\n"
    }
    return out
}

type point = { x: num, y: num }

getters(point, "x y")

fn order(a: num, b: num) -> [num] {
    var low = a
    var high = b
    when { low > high -> { code.swap(low, high) } }
    return [low, high]
}

var count = 0
code.repeat(3, count += 1)

let p = point { x: 3, y: 4 }
assert(point_x(p) + point_y(p) == 7, "Expected getters from a macro")
assert(shown(1 + 2) == ["1 + 2", 3], "Expected the text and the value of an expression")
assert(order(5, 2) == [2, 5], "Expected a macro from another file inside a function")
assert(count == 3, "Expected three statements from one call")
