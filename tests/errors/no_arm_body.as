# a when that ends a body gives the value of the function, so it must have an arm that is true

fn sign(n: num) -> str {
    when {
        n < 0 -> "negative"
        n > 0 -> "positive"
    }
}
let zero = [0][0]
print(sign(zero))
