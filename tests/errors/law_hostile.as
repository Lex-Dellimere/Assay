# a condition that faults on some bytes breaks the law that decode never faults

type pick = u8 where [1][it] > 0
type frame = { pick: pick }
print(1)
