# the array methods that take a function

# sorts copies so that a less that fails or changes the array leaves it as it was
fn sort_by(items: array, less: fn) -> array {
    let n = len(items)
    var src = fill(n, nil), dst = fill(n, nil), width = 1
    for i in 0..n { src[i] = items[i] }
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
    when { len(items) != n -> error("the array changed length while it was sorted") }
    for i in 0..n { items[i] = src[i] }
    return items
}

pub fn sort(items: array, less: fn? = nil) -> array {
    when {
        less == nil -> _sort(items)
        else -> sort_by(items, less)
    }
}

pub fn map(items: array, f: fn) -> array {
    let out = []
    for x in items { out.push(f(x)) }
    return out
}

pub fn filter(items: array, f: fn) -> array {
    let out = []
    for x in items { when { f(x) -> { out.push(x) } } }
    return out
}

pub fn fold(items: array, f: fn, start: any) -> any {
    var acc = start
    for x in items { acc = f(acc, x) }
    return acc
}

pub fn each(items: array, f: fn) -> array {
    for x in items { f(x) }
    return items
}

pub fn any(items: array, f: fn) -> bool {
    for x in items { when { f(x) -> { return true } } }
    return false
}

pub fn all(items: array, f: fn) -> bool {
    for x in items { when { not f(x) -> { return false } } }
    return true
}
