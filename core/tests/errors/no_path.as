pick(n) =
    where n >= 0 and n <= 9
    table n > 4
        yes -> bonus = 1
        no -> nothing
    bonus
print pick(1)
