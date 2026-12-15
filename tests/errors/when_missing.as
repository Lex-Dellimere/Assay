# a when over choices must answer every combination

type state = locked | unlocked
type event = coin | push

fn step(s: state, e: event) -> state {
    when s, e {
        locked, coin -> unlocked
        locked, push -> locked
        unlocked, coin -> locked
    }
}

print(step(locked, coin))
