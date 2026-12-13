def make(step):
    n = 0
    def nxt():
        nonlocal n
        n += step
        return n
    return nxt
def run():
    total = 0
    for i in range(300000):
        nxt = make(i % 3)
        nxt()
        nxt()
        total += nxt()
    return total
print(run())
