# an error that no try catches ends the program

fn checked(n) { when { n < 0 -> error("negative input", n), else -> n } }
checked(-2)
