# f32 holds only the numbers that it can keep exactly

type sample = { gain: f32 }
print(sample { gain: 0.1 })
