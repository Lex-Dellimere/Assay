class Point
  def initialize(x, y); @x = x; @y = y; end
  def len2; @x * @x + @y * @y; end
end
def run
  total = 0
  i = 0
  while i < 1500000
    total += Point.new(i % 10, 2).len2
    i += 1
  end
  total
end
puts run
