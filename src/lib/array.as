# the array methods that take a function

fn sort_by(items: array, less: fn) -> array {
    let n = len(items)
    var src = items, dst = fill(n, nil), width = 1
    for width < n {
        var lo = 0
        for lo < n {
            var mid = lo + width, hi = lo + width * 2
            when { mid > n -> { mid = n } }
            when { hi > n -> { hi = n } }
            var a = lo, b = mid
            for k in lo..hi {
                let left = when {
                    a >= mid -> false
                    b >= hi -> true
                    else -> not less(src[b], src[a])
                }
                when {
                    left -> { dst[k] = src[a]; a += 1 }
                    else -> { dst[k] = src[b]; b += 1 }
                }
            }
            lo += width * 2
        }
        let held = src
        src = dst
        dst = held
        width *= 2
    }
    when {
        src != items -> { for i in 0..n { items[i] = src[i] } }
    }
    return items
}

new nil {
    sort: fn (less = nil) {
        when {
            less == nil -> _sort(self)
            else -> sort_by(self, less)
        }
    },
    map: fn (f) {
        let out = []
        for x in self { out.push(f(x)) }
        return out
    },
    filter: fn (f) {
        let out = []
        for x in self { when { f(x) -> { out.push(x) } } }
        return out
    },
    fold: fn (f, start) {
        var acc = start
        for x in self { acc = f(acc, x) }
        return acc
    },
    each: fn (f) {
        for x in self { f(x) }
        return self
    },
    any: fn (f) {
        for x in self { when { f(x) -> { return true } } }
        return false
    },
    all: fn (f) {
        for x in self { when { not f(x) -> { return false } } }
        return true
    }
}
