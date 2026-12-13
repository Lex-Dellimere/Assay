`method calls: six million calls that read a property through self`

def run = fun () -> {
    def zoo = new nil {
        a: 1, b: 2, c: 3,
        get_a: fun () -> self.a,
        get_b: fun () -> self.b,
        get_c: fun () -> self.c
    };
    var sum = 0;
    for (i in 0..2000000) { sum += zoo.get_a() + zoo.get_b() + zoo.get_c(); }
    ret sum;
};

printf("?\n", run());
