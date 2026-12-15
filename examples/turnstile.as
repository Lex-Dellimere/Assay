# a turnstile as a state machine, with checks that hold for every state

let locked = 0, unlocked = 1
let coin = 0, push = 1
let state_names = ["locked", "unlocked"], event_names = ["coin", "push"]

type is_state = int where it == locked or it == unlocked
type is_event = int where it == coin or it == push

fn step(s: is_state, e: is_event) -> is_state {
    when {
        e == coin -> unlocked
        else -> locked
    }
}

check step(locked, coin) == unlocked
check all s: is_state -> step(step(s, coin), push) == locked
check all s: is_state, e: is_event -> step(step(s, e), e) == step(s, e)

var now = locked
for e in [coin, push, push, coin] {
    now = step(now, e)
    print("{event_names[e]} gives {state_names[now]}")
}
