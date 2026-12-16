# repeating the empty string any number of times gives the empty string at once
assert("".repeat(2147483647) == "", "Expected an empty repeat to be empty")
assert("".repeat(1000000000000) == "", "Expected an empty repeat of a huge count")
print("repeated")
