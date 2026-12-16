# a buffer slot taken from a pool is a once value and every path must give it back

type slot = u8 once

fn take(n: u8) -> slot { n }

fn give_back(s: slot) -> nil {
    print("slot {s} came back")
}

fn handle(request: str) -> nil {
    let s = take(len(request) + 1)
    when {
        request == "" -> {
            print("empty request")
            give_back(s)
        }
        request == "ping" -> {
            print("pong")
            give_back(s)
        }
        else -> {
            print("unknown request {request}")
            give_back(s)
        }
    }
}

for request in ["ping", "", "status"] {
    handle(request)
}
