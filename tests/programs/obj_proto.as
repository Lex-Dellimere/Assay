# a trait is looked up when a property is read, so objects share its methods

let seq = new nil {
    next: fn () {
        let x = self.curr

        self.curr = x + self.s

        x
    }
}

fn make_seq(initial: num, step: num) -> object {
    new seq {
        curr: initial,
        s: step
    }
}

let iota = make_seq(0, 1)

assert(iota.next() == 0, "Expected 0")
assert(iota.next() == 1, "Expected 1")
