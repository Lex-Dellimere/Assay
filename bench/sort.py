def run():
    items = []
    seed = 42
    for i in range(300000):
        seed = (seed * 69069 + 12345) % 2147483648
        items.append(seed)
    items.sort()
    return items[150000]
print(run())
