# an error raised again reports the place that raised it
fn a() -> nil { error("first") }
fn b() -> nil { error("second") }
let e = try a() catch err { err }
let x = try b() catch err { err }
error(e)
