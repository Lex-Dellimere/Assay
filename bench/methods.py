class Zoo:
    def __init__(self):
        self.a, self.b, self.c = 1, 2, 3
    def get_a(self): return self.a
    def get_b(self): return self.b
    def get_c(self): return self.c
def run():
    zoo = Zoo()
    total = 0
    for i in range(2000000):
        total += zoo.get_a() + zoo.get_b() + zoo.get_c()
    return total
print(run())
