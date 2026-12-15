# unbounded recursion stops with a stack overflow

fn deep(n) { deep(n + 1) }
deep(0)
