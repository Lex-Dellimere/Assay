# each return tests its own value of a gives, in machine code and in the interpreter

fn tested(n: num) -> num
    gives r: (1 + r) > 0.5
{
    when { n < 0 -> { return 0 - 1 } }
    return 2.5
}

print(tested(3))
print(tested(-3))
