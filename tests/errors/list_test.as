# the test of the item type runs on every item

type nat = int where it >= 0

fn total(xs: [nat]) -> int { len(xs) }

let items = [1, 2]
items.push(-3)
print(total(items))
