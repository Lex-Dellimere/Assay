# a when over choices names each combination that no arm answers

type state = locked | unlocked
type event = coin | push

fn step(s: state, e: event) -> state {
    when s, e {
        locked, coin -> unlocked
    }
}

print(step(locked, coin))
