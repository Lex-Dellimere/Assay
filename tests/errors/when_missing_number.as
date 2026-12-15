# a choice with numbers counts as a choice

type kind = ping: 1 | pong: 2 as u8

fn pick(k: kind) -> int {
    when k {
        ping -> 10
    }
}

print(pick(ping))
