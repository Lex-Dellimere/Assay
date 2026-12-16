# the check pass tries a parameter of type any with each kind of small value
fn size(x: any) -> int where type(x) == "string" or type(x) == "array" { len(x) }
fn kind(x: any?) -> str { type(x) }
fn pair(a: any, b: bool) -> str { "{type(a)} {b}" }

assert(
    size("abc") == 3 and kind(nil) == "nil" and pair(0.5, true) == "number true",
    "Expected the functions to run"
)
