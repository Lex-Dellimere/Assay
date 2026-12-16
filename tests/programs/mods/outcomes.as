# a pub choice whose alternatives carry values
pub type spot = { x: int, y: int }
pub type outcome = found(spot) | missing(str) | unknown

pub fn look(x: int) -> any {
    when {
        x > 0 -> found(spot { x: x, y: x * 2 })
        x < 0 -> missing("below")
        else -> unknown
    }
}
