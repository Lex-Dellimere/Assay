# a module gives the value of its last statement

var loads = 0
loads += 1

fn area(w: num, h: num) -> num { w * h }

new nil {
    area: area,
    square: fn (w) { area(w, w) },
    loads: fn () { loads }
}
