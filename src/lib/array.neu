`the array methods that take a function`

def sort_by = fun (items, less) -> {
    def n = #items;
    var src = items, dst = fill(n, nil), width = 1;
    loop (nil; width < n; width *= 2) {
        var lo = 0;
        loop (nil; lo < n; lo += width * 2) {
            var mid = lo + width, hi = lo + width * 2;
            cond { mid > n: { mid = n; } }
            cond { hi > n: { hi = n; } }
            var a = lo, b = mid;
            for (k in lo..hi) {
                def left = cond {
                    a >= mid: false,
                    b >= hi: true,
                    else: !less(src[b], src[a])
                };
                cond {
                    left: { dst[k] = src[a]; a += 1; },
                    else: { dst[k] = src[b]; b += 1; }
                }
            }
        }
        def held = src;
        src = dst;
        dst = held;
    }
    cond {
        src != items: { for (i in 0..n) { items[i] = src[i]; } }
    }
    ret items;
};

new nil {
    sort: fun (less = nil) -> cond {
        ?less: _sort(self),
        else: sort_by(self, less)
    },
    map: fun (f) -> {
        def out = [];
        for (x in self) { out.push(f(x)); }
        ret out;
    },
    filter: fun (f) -> {
        def out = [];
        for (x in self) { cond { f(x): { out.push(x); } } }
        ret out;
    },
    fold: fun (f, start) -> {
        var acc = start;
        for (x in self) { acc = f(acc, x); }
        ret acc;
    },
    each: fun (f) -> {
        for (x in self) { f(x); }
        ret self;
    },
    any: fun (f) -> {
        for (x in self) { cond { f(x): { ret true; } } }
        ret false;
    },
    all: fun (f) -> {
        for (x in self) { cond { !f(x): { ret false; } } }
        ret true;
    }
};
