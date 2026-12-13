def make(step)
  n = 0
  -> { n += step; n }
end
def run
  total = 0
  i = 0
  while i < 300000
    nxt = make(i % 3)
    nxt.call
    nxt.call
    total += nxt.call
    i += 1
  end
  total
end
puts run
