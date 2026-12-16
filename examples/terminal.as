# a card terminal whose rules about money are all checked before the first request runs
use bytes
use math

type cents = int where it >= 0
type hold = cents once
type op = sale: 1 | refund: 2 as u8
type request = { op: op, total: u32, coupon: u32 } big
type band = { from: cents, percent: int }

static bands = [
    band { from: 0, percent: 0 },
    band { from: 100, percent: 3 },
    band { from: 10000, percent: 2 }
]

fn fee(amount: cents) -> cents
    gives r: r <= amount
{
    var percent = 0
    for b in bands {
        when { amount >= b.from -> { percent = b.percent } }
    }
    math.floor(amount * percent / 100)
}

fn authorize(amount: cents) -> hold { amount }
fn capture(h: hold) -> cents { h }
fn release(h: hold) -> nil { }

fn net(total: cents, coupon: cents) -> cents
    where coupon < total
{
    total - coupon
}

fn charge(total: cents, coupon: cents) -> cents {
    let h = authorize(total)
    when {
        coupon >= total -> {
            release(h)
            0
        }
        else -> net(capture(h), coupon)
    }
}

check charge(500, 120) == 380
check all t: cents, c: cents -> charge(t, c) <= t
check all t: cents, c: cents -> charge(t, c) <= charge(t, 0)

fn covered(r: request) -> bool { r.coupon >= r.total }

fn settle(r: request) -> str {
    when r.op, covered(r) {
        sale, false -> {
            let due = charge(r.total, r.coupon)
            "sale of {r.total} less {r.coupon} charges {due} with a fee of {fee(due)}"
        }
        sale, true -> "sale of {r.total} is paid by the coupon"
        refund, any -> "refund of {r.total}"
    }
}

let wire = [
    "01000001f400000078",
    "010000006400000096",
    "020000271000000000",
    "03000001f400000000",
    "0100"
]

for hex in wire {
    print(try settle(request.decode(bytes.hex_decode(hex))) catch e { "refused, {e.data}" })
}
