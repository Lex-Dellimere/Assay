def run():
    items = []
    for i in range(3000000):
        items.append(i)
    total = 0
    for x in items:
        total += x
    return total
print(run())
