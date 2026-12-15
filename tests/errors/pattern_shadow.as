# a pattern cannot define a name that is visible

let total = 3
fn report(pair: array) -> num {
    let [count, total] = pair
    return count + total
}
