# reading a field the record does not have is a runtime error

type spot = { x: num }

let point = spot { x: 1 }
point.y
