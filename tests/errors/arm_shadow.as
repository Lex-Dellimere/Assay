# a definition in a when arm cannot define a name of the top level again

let total = 1
when { total > 0 -> let total = 2 }
