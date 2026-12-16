share(total, people) =
    where total >= 0 and total <= 1000
    where people >= 0 and people <= 10
    total / people
print share(10, 2)
