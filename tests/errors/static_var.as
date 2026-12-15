# a static reads no var

var count = 0

fn bump() -> int {
    count += 1
    return count
}

static seen = bump()
print(seen)
