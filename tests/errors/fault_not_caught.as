# try catches failures raised by error, and a fault passes through it

let items = [1, 2]
let third = try items[2] catch e { 0 }
