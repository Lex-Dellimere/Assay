# the test of a record type runs when a record is made

type range = { low: int, high: int } where it.low <= it.high
print(range { low: 3, high: 1 })
