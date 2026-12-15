`a definition in a cond arm cannot define a name of the top level again`

def total = 1;
cond { total > 0: def total = 2; }
