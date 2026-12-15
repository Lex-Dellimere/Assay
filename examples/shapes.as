# records with functions attached by their first parameter

type kind = square | triangle | hexagon
type length = num where it > 0
type shape = { kind: kind, side: length }

fn sides(s: shape) -> int {
    when s.kind {
        square -> 4
        triangle -> 3
        hexagon -> 6
    }
}

fn perimeter(s: shape) -> num { s.sides() * s.side }

for s in [shape { kind: square, side: 2 }, shape { kind: hexagon, side: 1.5 }] {
    print("{s.kind} has {s.sides()} sides and a perimeter of {s.perimeter()}")
}
