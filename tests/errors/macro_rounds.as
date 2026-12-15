# a macro whose code calls itself never ends

macro again(e) { "again({e})" }

again(1)
