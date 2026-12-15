# array types and map types name arrays and maps by what they hold

type nat = int where it >= 0
type table = [str: nat]
type grid = [[int]]

fn total(xs: [nat]) -> nat {
    var sum = 0
    for x in xs { sum += x }
    return sum
}

fn best(scores: table) -> nat {
    var top = 0
    for name in scores { when { scores[name] > top -> { top = scores[name] } } }
    return top
}

fn rows(g: grid) -> int { len(g) }
fn names(xs: [str]?) -> int { when { xs == nil -> 0, else -> len(xs) } }
fn mixed(m: [int: [num]]) -> int { len(m) }

assert(total([]) == 0 and total([1, 2, 3]) == 6, "Expected an array of a narrowed type")
assert(best(["a": 3, "b": 9]) == 9, "Expected a map of a narrowed type")
assert(rows([[1], [2, 3], []]) == 3, "Expected an array of arrays")
assert(names(nil) == 0 and names(["x"]) == 1, "Expected ? after an array type")
assert(mixed([1: [0.5], 2: []]) == 2, "Expected a map of arrays")

fn grown(xs: [num]) -> [num] { xs.concat([1]) }
assert(grown([2]) == [2, 1], "Expected an array type for a result")
