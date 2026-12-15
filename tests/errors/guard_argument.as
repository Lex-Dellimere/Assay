# a call that breaks the guard of a parameter is a fault at the call

fn area(w: num, h: num) -> num { w * h }
area(2, "3")
