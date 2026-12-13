def run():
    parts = []
    for i in range(300000):
        parts.append("item " + str(i))
    back = ",".join(parts).split(",")
    total = 0
    for s in back:
        total += len(s.upper())
    return total
print(run())
