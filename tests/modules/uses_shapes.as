# imports a module that sits beside this one

let shapes = import "shapes"

new nil { double_area: fn (w, h) { shapes.area(w, h) * 2 } }
