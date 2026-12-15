# a once value that one arm hands on and another keeps

type mask = u32 once

fn take(bits: u32) -> mask { bits }

fn release(m: mask) -> nil { }

fn drops(fast: bool) -> nil {
    let m = take(3)
    when { fast -> release(m) }
}

drops(true)
