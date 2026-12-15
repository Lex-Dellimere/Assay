# an error that no try catches ends the program

fn checked(n: num) -> num { when { n < 0 -> error("negative input", n), else -> n } }
checked(-2)
