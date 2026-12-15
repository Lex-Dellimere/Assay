# a once value handed on twice

type mask = u32 once

fn take(bits: u32) -> mask { bits }

fn release(m: mask) -> nil { }

fn twice() -> nil {
    let m = take(1)
    release(m)
    release(m)
}

twice()
