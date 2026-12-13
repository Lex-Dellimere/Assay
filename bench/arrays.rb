def run
  items = []
  i = 0
  while i < 3000000
    items.push(i)
    i += 1
  end
  total = 0
  items.each { |x| total += x }
  total
end
puts run
