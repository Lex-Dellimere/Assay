# every item of an array must be of the item type

fn total(xs: [int]) -> int {
    var sum = 0
    for x in xs { sum += x }
    return sum
}

let items = [1, 2]
items.push("three")
print(total(items))
