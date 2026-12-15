# a var of a function that is never assigned again is a load error

fn tally(items: array) -> int {
    var count = len(items)
    return count
}
