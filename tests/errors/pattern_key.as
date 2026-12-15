# a map pattern needs each of its keys

fn place(entry) {
    let { x, y } = entry
    return x + y
}
print(place(["x": 1, "y": 2]))
print(place(["x": 1]))
