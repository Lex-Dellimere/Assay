# the collector waits while a function runs unless memory runs out

pub fn hold(f: fn) -> any {
    _hold()
    let done = try f() catch e {
        _release()
        error(e)
    }
    _release()
    return done
}
