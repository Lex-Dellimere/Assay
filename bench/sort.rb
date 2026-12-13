def run
  items = []
  seed = 42
  300000.times do
    seed = (seed * 69069 + 12345) % 2147483648
    items.push(seed)
  end
  items.sort!
  items[150000]
end
puts run
