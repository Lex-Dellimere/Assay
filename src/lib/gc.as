# the collector waits while a function runs and a region frees what a function made

pub fn hold(f: fn) -> any {
    _hold()
    let done = try f() catch e {
        _release()
        error(e)
    }
    _release()
    return done
}

pub fn region(f: fn) -> any {
    _enter()
    let done = try f() catch e {
        _leave(false)
        error(e)
    }
    _leave(true)
    return done
}
