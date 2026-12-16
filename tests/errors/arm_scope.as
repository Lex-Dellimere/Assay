# a name defined in an arm without braces is not visible after the when

let n = 2
when { n > 1 -> let z = 1 }
print(z)
