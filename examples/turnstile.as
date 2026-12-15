# a turnstile as a state machine, with a choice for its states and every case answered

type state = locked | unlocked
type event = coin | push

fn step(s: state, e: event) -> state {
    when s, e {
        locked, coin -> unlocked
        unlocked, coin -> unlocked
        any, push -> locked
    }
}

check step(locked, coin) == unlocked
check all s: state -> step(step(s, coin), push) == locked
check all s: state, e: event -> step(step(s, e), e) == step(s, e)

var now = locked
for e in [coin, push, push, coin] {
    now = step(now, e)
    print("{e} gives {now}")
}
