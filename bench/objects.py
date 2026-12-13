class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y
    def len2(self):
        return self.x * self.x + self.y * self.y
def run():
    total = 0
    for i in range(1500000):
        p = Point(i % 10, 2)
        total += p.len2()
    return total
print(run())
