`a turnstile as a state machine, with checks that hold for every state`

def locked = 0, unlocked = 1;
def coin = 0, push = 1;
def state_names = ["locked", "unlocked"], event_names = ["coin", "push"];

def is_state = fun (s: int) -> s == locked || s == unlocked;
def is_event = fun (e: int) -> e == coin || e == push;

def step = fun (s: is_state, e: is_event): is_state -> cond {
    e == coin: unlocked,
    else: locked
};

check step(locked, coin) == unlocked;
check fun (s: is_state) -> step(step(s, coin), push) == locked;
check fun (s: is_state, e: is_event) -> step(step(s, e), e) == step(s, e);

var now = locked;
for (e in [coin, push, push, coin]) {
    now = step(now, e);
    printf("? gives ?\n", event_names[e], state_names[now]);
}
