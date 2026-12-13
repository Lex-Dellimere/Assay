def run
  sum = 0
  i = 0
  while i < 10000000
    sum += i % 7
    i += 1
  end
  sum
end
puts run
