# a trait is looked up when a property is read, so objects share its methods

let Seq = new nil {
    next: fn () {
        let x = self.curr

        self.curr = x + self.s

        x
    }
}

fn makeSeq(initial, step) {
    new Seq {
        curr: initial,
        s: step
    }
}

let iota = makeSeq(0, 1)

assert(iota.next() == 0, "Expected 0")
assert(iota.next() == 1, "Expected 1")
