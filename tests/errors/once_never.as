# a once value never handed on

type mask = u32 once

fn take(bits: u32) -> mask { bits }

fn kept() -> nil {
    let m = take(1)
    print("kept")
}

kept()
