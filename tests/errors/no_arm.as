# a when that gives a value must have an arm that is true

fn grade(n) { when { n > 5 -> "high", n < 2 -> "low" } }
grade(3)
