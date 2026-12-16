# a once value handed on three times

type mask = u32 once

fn take(bits: u32) -> mask { bits }

fn release(m: mask) -> nil { }

fn thrice() -> nil {
    let m = take(1)
    release(m)
    release(m)
    release(m)
}

thrice()
