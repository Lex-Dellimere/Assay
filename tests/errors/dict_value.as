# every value of a map must be of the value type

type nat = int where it >= 0

fn best(scores: [str: nat]) -> int { len(scores) }

let marks = ["a": 1, "b": -1]
print(best(marks))
