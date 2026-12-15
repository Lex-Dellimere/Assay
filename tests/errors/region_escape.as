# a value made in a region and held by an older array
use gc

let kept = []
gc.region(fn () { kept.push([1, 2]) })
