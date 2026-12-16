# a once value that two of three arms keep

type mask = u32 once

fn take(bits: u32) -> mask { bits }

fn release(m: mask) -> nil { }

fn drops(a: bool, b: bool) -> nil {
    let m = take(3)
    when {
        a -> release(m)
        b -> print("kept")
        else -> print("also kept")
    }
}

drops(true, false)
