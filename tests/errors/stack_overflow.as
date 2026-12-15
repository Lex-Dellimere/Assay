# unbounded recursion stops with a stack overflow

fn deep(n: int) -> any { deep(n + 1) }
deep(0)
