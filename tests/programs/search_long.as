# a search for a part that nearly matches at every index takes time in proportion to the text
let hay = "a".repeat(1000000)
let near = "a".repeat(50000) + "b"
assert(hay.find(near) == nil, "Expected find to give nil")
assert(not hay.has(near), "Expected has to give false")
assert(len(hay.split(near)) == 1, "Expected split to give the whole text")
assert(hay.replace(near, "x") == hay, "Expected replace to change nothing")
assert((hay + near).find(near) == 1000000, "Expected the match at the end")
print("searched")
