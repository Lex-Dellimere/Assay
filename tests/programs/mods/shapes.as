# a file that another file uses runs once

var loads = 0
loads += 1

pub fn area(w: num, h: num) -> num { w * h }

pub fn square(w: num) -> num { area(w, w) }

pub fn runs() -> int { loads }

pub type point = { x: num, y: num }

pub type side = left | right

pub fn norm(p: point) -> num { p.x * p.x + p.y * p.y }

fn hidden(p: point) -> num { p.x }
