# a pattern cannot be a name made by var

var limit = 1
let x = 1
print(when x { limit -> "var", else -> "no" })
