`objects: one and a half million small objects, each used once and dropped`

def run = fun () -> {
    def Point = new nil { len2: fun () -> self.x * self.x + self.y * self.y };
    var total = 0;
    for (i in 0..1500000) {
        def p = new Point { x: i % 10, y: 2 };
        total += p.len2();
    }
    ret total;
};

printf("?\n", run());
