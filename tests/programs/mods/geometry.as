# the code that geometry.asd describes
type point = { x: num, y: num }

fn area(w: num, h: num) -> num where w >= 0 and h >= 0 {
    return w * h
}

fixed fn square(w: num) -> num { w * w }

fn helper() -> num { 1 }
