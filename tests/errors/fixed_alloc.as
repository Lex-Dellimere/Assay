# fixed code allocates nothing

fixed fn label(n: num) -> num {
    let made = [n]
    return made[0]
}

print(label(1))
