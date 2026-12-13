`a trait is looked up when a property is read, so objects share its methods`

def Seq = new nil {
    next: fun () -> {
        def x = self.curr;

        self.curr = x + self.s;

        (x);
    }
};

def makeSeq = fun (initial, step) -> new Seq {
    curr: initial,
    s: step
};

def iota = makeSeq(0, 1);

assert(iota.next() == 0, "Expected 0");
assert(iota.next() == 1, "Expected 1");
