# the code a macro gives must read as code

macro broken(e) { "print(1 +)" }

broken(1)
