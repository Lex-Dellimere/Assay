# a var pattern whose names are never assigned is a load error

fn sum(pair: array) -> int {
    var [left, right] = pair
    return left + right
}
